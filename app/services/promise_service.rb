class PromiseService
  class AuthorizationError < StandardError; end

  def self.create(performer:, customer:, params:)
    promise = Promise.new(
      performer: performer,
      customer: customer,
      title: params[:title],
      conditions_of_satisfaction: params[:conditions_of_satisfaction],
      so_that: params[:so_that],
      deadline: params[:deadline]
    )

    if promise.save
      promise.versions.create!(
        version_number: 1,
        actor: performer,
        action: "offered",
        title: promise.title,
        conditions_of_satisfaction: promise.conditions_of_satisfaction,
        so_that: promise.so_that,
        deadline: promise.deadline
      )
      NotificationService.promise_offered(promise)
      FernandoAutoRespondJob.set(wait: 15.seconds).perform_later(promise.id)
      VerifyChallengesJob.perform_later(performer.id)
    end

    promise
  end

  def self.accept(promise:, actor:)
    authorize_customer!(promise, actor)
    promise.accept!(actor: actor)
    NotificationService.promise_accepted(promise)
  end

  def self.decline(promise:, actor:, note: nil)
    authorize_customer!(promise, actor)
    promise.decline!(actor: actor, note: note)
    NotificationService.promise_declined(promise)
  end

  def self.report(promise:, actor:, note:)
    authorize_participant!(promise, actor)
    raise ArgumentError, "Note is required for a status update" if note.blank?

    next_version = (promise.versions.maximum(:version_number) || 0) + 1
    promise.versions.create!(
      version_number: next_version,
      actor: actor,
      action: "reported",
      title: promise.title,
      conditions_of_satisfaction: promise.conditions_of_satisfaction,
      so_that: promise.so_that,
      deadline: promise.deadline,
      note: note
    )
    FernandoAutoRespondJob.set(wait: 15.seconds).perform_later(promise.id)
  end

  def self.fulfill(promise:, actor:, note: nil)
    authorize_performer!(promise, actor)
    promise.fulfill!(actor: actor, note: note)
    NotificationService.fulfillment_reported(promise)
    FernandoAutoRespondJob.set(wait: 15.seconds).perform_later(promise.id)
  end

  def self.confirm(promise:, actor:, satisfied:, note: nil)
    authorize_customer!(promise, actor)
    if satisfied
      promise.confirm_satisfied!(actor: actor, note: note)
      NotificationService.promise_satisfied(promise)
      VerifyChallengesJob.perform_later(promise.performer_id)
    else
      promise.confirm_not_satisfied!(actor: actor, note: note)
      NotificationService.promise_not_satisfied(promise)
    end
  end

  def self.propose_renegotiation(promise:, actor:, new_title: nil, new_conditions: nil, new_so_that: nil, new_deadline: nil, note: nil)
    authorize_participant!(promise, actor)
    promise.propose_renegotiation!(
      actor: actor,
      new_title: new_title,
      new_conditions: new_conditions,
      new_so_that: new_so_that,
      new_deadline: new_deadline,
      note: note
    )
    NotificationService.renegotiation_proposed(promise, actor)
    FernandoAutoRespondJob.set(wait: 15.seconds).perform_later(promise.id)
  end

  def self.confirm_renegotiation(promise:, actor:)
    authorize_other_party!(promise, actor)
    promise.confirm_renegotiation!(actor: actor)
    NotificationService.renegotiation_confirmed(promise)
  end

  def self.propose_cancellation(promise:, actor:, note: nil)
    authorize_participant!(promise, actor)
    promise.propose_cancellation!(actor: actor, note: note)
    NotificationService.cancellation_proposed(promise, actor)
    FernandoAutoRespondJob.set(wait: 15.seconds).perform_later(promise.id)
  end

  def self.confirm_cancellation(promise:, actor:)
    authorize_other_party!(promise, actor)
    promise.confirm_cancellation!(actor: actor)
    NotificationService.promise_cancelled(promise)
  end

  def self.reject_cancellation(promise:, actor:, note: nil)
    authorize_other_party!(promise, actor)
    promise.reject_cancellation!(actor: actor, note: note)
  end

  private_class_method def self.authorize_performer!(promise, actor)
    raise AuthorizationError, "Only the performer can do this" unless promise.performer_id == actor.id
  end

  private_class_method def self.authorize_customer!(promise, actor)
    raise AuthorizationError, "Only the customer can do this" unless promise.customer_id == actor.id
  end

  private_class_method def self.authorize_participant!(promise, actor)
    unless promise.performer_id == actor.id || promise.customer_id == actor.id
      raise AuthorizationError, "Only a participant can do this"
    end
  end

  private_class_method def self.authorize_other_party!(promise, actor)
    proposer = promise.renegotiation_proposed_by || promise.cancel_proposed_by
    if actor.id == proposer
      raise AuthorizationError, "The other party must confirm"
    end
    authorize_participant!(promise, actor)
  end
end
