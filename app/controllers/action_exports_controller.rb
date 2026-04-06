class ActionExportsController < ApplicationController
  include RequireModule
  include ActionGameSidebar
  requires_module :action_game

  def new
  end

  def preview
    @date = Date.parse(params[:date])
    @tz = Current.user.timezone

    @aktions = Current.user.aktions
      .where(timeslot: @date.in_time_zone(@tz).beginning_of_day..@date.in_time_zone(@tz).end_of_day)
      .by_timeslot.reverse

    @calendar = GoogleCalendarService.new
    cal_events = @calendar.fetch_events_raw(@date, timezone: @tz)
    cal_by_time = cal_events.index_by { |e| e.start.date_time.iso8601 }

    @new_exports = []
    @conflicts = []
    @unchanged = []

    @aktions.each do |aktion|
      ts_key = aktion.timeslot.iso8601
      cal_event = cal_by_time[ts_key]

      if cal_event.nil?
        @new_exports << aktion
      elsif export_differs?(aktion, cal_event)
        @conflicts << { aktion: aktion, calendar: cal_event }
      else
        @unchanged << aktion
      end
    end
  rescue Google::Apis::Error => e
    redirect_to new_action_export_path, alert: "Google Calendar error: #{e.message}"
  end

  def create
    date = Date.parse(params[:date])
    tz = Current.user.timezone
    aktion_ids = params[:aktion_ids] || []
    created = 0
    updated = 0

    calendar = GoogleCalendarService.new
    cal_events = calendar.fetch_events_raw(date, timezone: tz)
    cal_by_time = cal_events.index_by { |e| e.start.date_time.iso8601 }

    aktions = Current.user.aktions.where(id: aktion_ids)
    aktions.each do |aktion|
      ts_key = aktion.timeslot.iso8601
      existing_event = cal_by_time[ts_key]

      if existing_event
        calendar.update_event(existing_event.id, aktion, timezone: tz)
        updated += 1
      else
        calendar.create_event(aktion, timezone: tz)
        created += 1
      end
    end

    parts = []
    parts << "#{created} exported" if created > 0
    parts << "#{updated} updated" if updated > 0
    message = parts.any? ? parts.join(", ") + "." : "Nothing to export."

    redirect_to actions_root_path, notice: message, status: :see_other
  rescue Google::Apis::Error => e
    redirect_to new_action_export_path, alert: "Google Calendar error: #{e.message}", status: :see_other
  end

  private

  def export_differs?(aktion, cal_event)
    parsed = parse_cal_event(cal_event)
    aktion.focus != parsed[:focus] ||
      aktion.flow_score != parsed[:flow_score] ||
      aktion.value_score != parsed[:value_score] ||
      aktion.flow_notes != parsed[:flow_notes] ||
      aktion.value_notes != parsed[:value_notes]
  end

  def parse_cal_event(event)
    title = (event.summary || "").strip
    description = (event.description || "").strip

    flow_score = nil
    value_score = nil
    focus = title

    if (m = title.match(/\A(\d)\/(\d)\s+(.*)/))
      flow_score = m[1].to_i
      value_score = m[2].to_i
      focus = m[3].strip
    elsif title.start_with?("/ ")
      focus = title[2..].strip
    end

    flow_notes = description[/FLOW\s*\d*:\s*(.*?)(?:\n|$)/i, 1]&.strip
    value_notes = description[/VALUE\s*\d*:\s*(.*?)(?:\n|$)/i, 1]&.strip

    {
      focus: focus,
      flow_score: flow_score,
      value_score: value_score,
      flow_notes: flow_notes.presence,
      value_notes: value_notes.presence
    }
  end
end
