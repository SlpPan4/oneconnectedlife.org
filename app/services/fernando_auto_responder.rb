class FernandoAutoResponder
  def self.handle(promise)
    return unless promise.customer.bot?

    case promise.status
    when "acceptance_pending"
      promise.accept!(actor: promise.customer)
    when "fulfilled_pending"
      promise.confirm_satisfied!(actor: promise.customer)
    when "cancel_proposed"
      promise.confirm_cancellation!(actor: promise.customer)
    when "renegotiating"
      promise.confirm_renegotiation!(actor: promise.customer)
    when "in_progress"
      # Respond to status updates (reports) — no state change
      respond_to_report(promise) if latest_action(promise) == "reported"
    end
  rescue PromiseStateMachine::InvalidTransition
    Rails.logger.info "[FernandoAutoResponder] Skipping — promise ##{promise.id} already transitioned to #{promise.reload.status}"
  end

  def self.respond_to_report(promise)
    next_version = (promise.versions.maximum(:version_number) || 0) + 1
    promise.versions.create!(
      version_number: next_version,
      actor: promise.customer,
      action: "report_acknowledged",
      title: promise.title,
      conditions_of_satisfaction: promise.conditions_of_satisfaction,
      so_that: promise.so_that,
      deadline: promise.deadline,
      note: "Okay, thanks for the heads up. Let me know if anything changes."
    )
  end

  private_class_method :respond_to_report

  def self.latest_action(promise)
    promise.versions.order(:version_number).last&.action
  end

  private_class_method :latest_action
end
