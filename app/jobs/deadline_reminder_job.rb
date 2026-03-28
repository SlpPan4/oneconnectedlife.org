class DeadlineReminderJob < ApplicationJob
  queue_as :default

  def perform
    Promise.where(status: "in_progress")
           .where(deadline_reminded_at: nil)
           .where("deadline > ? AND deadline <= ?", Time.current, 2.hours.from_now)
           .find_each do |promise|
      promise.update!(deadline_reminded_at: Time.current)
      NotificationService.deadline_approaching(promise)
    end
  end
end
