class ApplicationJob < ActiveJob::Base
  # Automatically retry jobs that encountered a deadlock
  # retry_on ActiveRecord::Deadlocked

  # Most jobs are safe to ignore if the underlying records are no longer available
  # discard_on ActiveJob::DeserializationError

  # Wrap a block in the user's timezone so Date.current, .today scopes,
  # beginning_of_day, etc. behave correctly. Use this around per-user
  # work in any recurring job that iterates users, since jobs run with
  # Time.zone = UTC by default.
  def with_user_timezone(user, &block)
    zone = user&.timezone.presence || "UTC"
    Time.use_zone(zone, &block)
  end
end
