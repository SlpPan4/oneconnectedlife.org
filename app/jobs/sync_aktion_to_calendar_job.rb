class SyncAktionToCalendarJob < ApplicationJob
  queue_as :default

  retry_on Google::Apis::ServerError, wait: :polynomially_longer, attempts: 5
  discard_on ActiveRecord::RecordNotFound

  def perform(aktion_id, action:, event_id: nil)
    case action.to_sym
    when :upsert
      perform_upsert(aktion_id)
    when :delete
      perform_delete(event_id)
    else
      raise ArgumentError, "unknown action: #{action.inspect}"
    end
  end

  private

  def perform_upsert(aktion_id)
    aktion = Aktion.find_by(id: aktion_id)
    return unless aktion
    return unless aktion.user&.admin?

    timezone = aktion.user.timezone.presence || "America/Los_Angeles"
    calendar = GoogleCalendarService.new

    if aktion.google_event_id.present?
      begin
        calendar.update_event(aktion.google_event_id, aktion, timezone: timezone)
      rescue Google::Apis::ClientError => e
        # Event was deleted on the calendar side — recreate.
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
  rescue Google::Apis::Error => e
    Rails.logger.error("[SyncAktionToCalendarJob] upsert failed for aktion=#{aktion_id}: #{e.class} #{e.message}")
    raise
  end

  def perform_delete(event_id)
    return if event_id.blank?

    GoogleCalendarService.new.delete_event(event_id)
  rescue Google::Apis::ClientError => e
    # Already gone — fine.
    return if e.status_code == 404 || e.status_code == 410
    Rails.logger.error("[SyncAktionToCalendarJob] delete failed for event=#{event_id}: #{e.class} #{e.message}")
    raise
  rescue Google::Apis::Error => e
    Rails.logger.error("[SyncAktionToCalendarJob] delete failed for event=#{event_id}: #{e.class} #{e.message}")
    raise
  end

  def create_and_store(calendar, aktion, timezone)
    result = calendar.create_event(aktion, timezone: timezone)
    aktion.update_columns(google_event_id: result.id) if result&.id
  end
end
