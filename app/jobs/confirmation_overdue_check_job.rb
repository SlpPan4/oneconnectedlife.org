class ConfirmationOverdueCheckJob < ApplicationJob
  queue_as :default

  def perform
    # Find promises where performer marked fulfilled but customer hasn't responded
    # and the deadline has passed
    Promise.where(status: "fulfilled_pending")
           .where("deadline < ?", Time.current)
           .find_each do |promise|
      next if promise.customer.bot?

      # Send a reminder first
      NotificationService.confirmation_overdue(promise)

      # Record as missed confirmation for accountability
      CustomerAccountabilityService.record_missed_confirmation(promise)

      # Lapse the promise since deadline passed
      promise.lapse!
      NotificationService.promise_lapsed(promise)
    end
  end
end
