class ActionImportsController < ApplicationController
  include RequireModule
  include ActionGameSidebar
  requires_module :action_game

  def new
  end

  def preview
    @date = Date.parse(params[:date])
    @tz = Current.user.timezone

    calendar = GoogleCalendarService.new
    @cal_actions = calendar.fetch_actions(@date)

    existing = Current.user.aktions
      .where(timeslot: @date.in_time_zone(@tz).beginning_of_day..@date.in_time_zone(@tz).end_of_day)
      .index_by { |a| a.timeslot.iso8601 }

    @new_actions = []
    @conflicts = []
    @unchanged = []

    @cal_actions.each do |cal|
      ts_key = cal[:timeslot].iso8601
      db = existing[ts_key]

      if db.nil?
        @new_actions << cal
      elsif action_differs?(cal, db)
        @conflicts << { calendar: cal, database: db }
      else
        @unchanged << cal
      end
    end
  rescue Google::Apis::Error => e
    redirect_to new_action_import_path, alert: "Google Calendar error: #{e.message}"
  end

  def create
    date = Date.parse(params[:date])
    tz = Current.user.timezone
    actions = params[:actions] || []
    imported = 0
    updated = 0

    actions.each do |action_params|
      timeslot = Time.zone.parse(action_params[:timeslot])
      existing = Current.user.aktions.find_by(timeslot: timeslot)

      attrs = {
        focus: action_params[:focus],
        flow_score: action_params[:flow_score].presence&.to_i,
        value_score: action_params[:value_score].presence&.to_i,
        flow_notes: action_params[:flow_notes].presence,
        value_notes: action_params[:value_notes].presence,
        choice_confirmed: true,
        completed: true
      }

      if existing
        existing.update!(attrs)
        updated += 1
      else
        Current.user.aktions.create!(attrs.merge(timeslot: timeslot))
        imported += 1
      end
    end

    parts = []
    parts << "#{imported} imported" if imported > 0
    parts << "#{updated} updated" if updated > 0
    message = parts.any? ? parts.join(", ") + "." : "Nothing to import."

    redirect_to actions_root_path, notice: message
  end

  private

  def action_differs?(cal, db)
    cal[:focus] != db.focus ||
      cal[:flow_score] != db.flow_score ||
      cal[:value_score] != db.value_score ||
      cal[:flow_notes] != db.flow_notes ||
      cal[:value_notes] != db.value_notes
  end
end
