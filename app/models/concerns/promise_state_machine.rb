module PromiseStateMachine
  extend ActiveSupport::Concern

  STATUSES = %w[acceptance_pending declined in_progress fulfilled_pending satisfied renegotiating cancel_proposed cancelled lapsed].freeze

  TERMINAL_STATUSES = %w[satisfied cancelled lapsed declined].freeze

  TRANSITIONS = {
    "acceptance_pending" => %w[in_progress declined],
    "in_progress" => %w[fulfilled_pending renegotiating cancel_proposed lapsed],
    "fulfilled_pending" => %w[satisfied in_progress lapsed],
    "satisfied" => %w[in_progress],
    "renegotiating" => %w[in_progress],
    "cancel_proposed" => %w[cancelled in_progress]
  }.freeze

  included do
    validates :status, inclusion: { in: STATUSES }
  end

  def terminal?
    TERMINAL_STATUSES.include?(status)
  end

  def can_transition_to?(new_status)
    TRANSITIONS.fetch(status, []).include?(new_status)
  end

  # Customer accepts the offered promise
  def accept!(actor:)
    transition_to!("in_progress", actor: actor, action: "accepted")
  end

  # Customer declines the offered promise
  def decline!(actor:, note: nil)
    transition_to!("declined", actor: actor, action: "declined", note: note) do
      self.decline_note = note
    end
  end

  # Performer marks promise as fulfilled
  def fulfill!(actor:, note: nil)
    transition_to!("fulfilled_pending", actor: actor, action: "fulfilled", note: note) do
      self.fulfillment_note = note
    end
  end

  # Customer confirms satisfied
  def confirm_satisfied!(actor:, note: nil)
    transition_to!("satisfied", actor: actor, action: "satisfied", note: note) do
      self.confirmation_note = note
    end
  end

  # Customer confirms not satisfied — reverts to in_progress
  def confirm_not_satisfied!(actor:, note: nil)
    transition_to!("in_progress", actor: actor, action: "not_satisfied", note: note) do
      self.confirmation_note = note
      self.fulfillment_note = nil
    end
  end

  # Either party proposes renegotiation with new terms
  def propose_renegotiation!(actor:, new_title: nil, new_conditions: nil, new_so_that: nil, new_deadline: nil, note: nil)
    transition_to!("renegotiating", actor: actor, action: "renegotiated", note: note) do
      self.renegotiation_proposed_by = actor.id
    end

    # Store proposed terms in the version record
    version = versions.last
    version.update!(
      title: new_title || title,
      conditions_of_satisfaction: new_conditions || conditions_of_satisfaction,
      so_that: new_so_that || so_that,
      deadline: new_deadline || deadline
    )
  end

  # Other party confirms renegotiation — apply new terms
  def confirm_renegotiation!(actor:)
    proposed_version = versions.where(action: "renegotiated").order(:created_at).last

    transition_to!("in_progress", actor: actor, action: "renegotiation_confirmed") do
      self.title = proposed_version.title
      self.conditions_of_satisfaction = proposed_version.conditions_of_satisfaction
      self.so_that = proposed_version.so_that
      self.deadline = proposed_version.deadline
      self.version_number += 1
      self.renegotiation_proposed_by = nil
    end
  end

  # Proposer withdraws renegotiation request
  def withdraw_renegotiation!(actor:)
    transition_to!("in_progress", actor: actor, action: "renegotiation_withdrawn") do
      self.renegotiation_proposed_by = nil
    end
  end

  # Either party proposes cancellation
  def propose_cancellation!(actor:, note: nil)
    transition_to!("cancel_proposed", actor: actor, action: "cancel_proposed", note: note) do
      self.cancel_proposed_by = actor.id
    end
  end

  # Other party confirms cancellation
  def confirm_cancellation!(actor:)
    transition_to!("cancelled", actor: actor, action: "cancel_confirmed")
  end

  # Reject a proposed cancellation — revert to in_progress
  def reject_cancellation!(actor:, note: nil)
    transition_to!("in_progress", actor: actor, action: "cancel_rejected", note: note) do
      self.cancel_proposed_by = nil
    end
  end

  # Performer revokes satisfaction on a bot-customer promise
  def revoke_satisfaction!(actor:)
    raise InvalidTransition, "Can only revoke satisfaction on bot-customer promises" unless customer.bot?

    transition_to!("in_progress", actor: actor, action: "satisfaction_revoked") do
      self.fulfillment_note = nil
      self.confirmation_note = nil
    end
  end

  # System marks as lapsed
  def lapse!
    transition_to!("lapsed", actor: performer, action: "lapsed")
  end

  private

  def transition_to!(new_status, actor:, action:, note: nil)
    raise InvalidTransition, "Cannot transition from #{status} to #{new_status}" unless can_transition_to?(new_status)

    transaction do
      yield if block_given?

      create_version!(actor: actor, action: action, note: note)
      update!(status: new_status)
    end
  end

  def create_version!(actor:, action:, note: nil)
    versions.create!(
      version_number: versions.count + 1,
      actor: actor,
      action: action,
      title: title,
      conditions_of_satisfaction: conditions_of_satisfaction,
      so_that: so_that,
      deadline: deadline,
      note: note
    )
  end

  class InvalidTransition < StandardError; end
end
