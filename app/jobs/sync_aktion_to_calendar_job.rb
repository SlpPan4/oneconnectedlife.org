class SyncAktionToCalendarJob < ApplicationJob
  queue_as :default

  retry_on Google::Apis::ServerError, wait: :polynomially_longer, attempts: 5
  discard_on ActiveRecord::RecordNotFound

  def perform(aktion_id, action:, event_id: nil, user_id: nil)
    case action.to_sym
    when :upsert
      perform_upsert(aktion_id)
    when :delete
      perform_delete(user_id, event_id)
    else
      raise ArgumentError, "unknown action: #{action.inspect}"
    end
  end

  private

  def perform_upsert(aktion_id)
    aktion = Aktion.find_by(id: aktion_id)
    return unless aktion
    return unless aktion.user&.calendar_sync_active?

    timezone = aktion.user.timezone.presence || "America/Los_Angeles"
    calendar = GoogleCalendarService.for_user(aktion.user)

    if aktion.google_event_id.present?
      begin
        calendar.update_event(aktion.google_event_id, aktion, timezone: timezone)
      rescue Google::Apis::ClientError => e
        if e.status_code == 404 || e.status_code == 410
          aktion.update_columns(google_event_id: nil)
          create_and_store(calendar, aktion, timezone)
        else
          raise
        end
      end
    else
      create_and_store(calendar, aktion, timezone)
    end

    aktion.user.google_calendar_connection&.update_columns(last_synced_at: Time.current)
  rescue Google::Apis::AuthorizationError, Signet::AuthorizationError => e
    # User revoked access in Google — mark broken and stop
    Aktion.find_by(id: aktion_id)&.user&.google_calendar_connection&.mark_broken!(e.message)
    Rails.logger.warn("[SyncAktionToCalendarJob] authorization revoked for aktion=#{aktion_id}")
  rescue Google::Apis::Error => e
    Rails.logger.error("[SyncAktionToCalendarJob] upsert failed for aktion=#{aktion_id}: #{e.class} #{e.message}")
    raise
  end

  def perform_delete(user_id, event_id)
    return if event_id.blank? || user_id.blank?

    user = User.find_by(id: user_id)
    return unless user&.google_calendar_connection&.active?

    GoogleCalendarService.for_user(user).delete_event(event_id)
  rescue Google::Apis::ClientError => e
    return if e.status_code == 404 || e.status_code == 410
    Rails.logger.error("[SyncAktionToCalendarJob] delete failed for event=#{event_id}: #{e.class} #{e.message}")
    raise
  rescue Google::Apis::AuthorizationError, Signet::AuthorizationError => e
    User.find_by(id: user_id)&.google_calendar_connection&.mark_broken!(e.message)
  rescue Google::Apis::Error => e
    Rails.logger.error("[SyncAktionToCalendarJob] delete failed for event=#{event_id}: #{e.class} #{e.message}")
    raise
  end

  def create_and_store(calendar, aktion, timezone)
    result = calendar.create_event(aktion, timezone: timezone)
    aktion.update_columns(google_event_id: result.id) if result&.id
  end
end
