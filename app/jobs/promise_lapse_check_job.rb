class PromiseLapseCheckJob < ApplicationJob
  queue_as :default

  def perform
    # Only lapse active promises here; fulfilled_pending are handled by
    # ConfirmationOverdueCheckJob which also tracks customer accountability
    Promise.where(status: "in_progress")
           .where("deadline < ?", Time.current)
           .find_each do |promise|
      promise.lapse!
      NotificationService.promise_lapsed(promise)
      VerifyChallengesJob.perform_later(promise.performer_id)
    end
  end
end
