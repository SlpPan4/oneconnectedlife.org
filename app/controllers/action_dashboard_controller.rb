class ActionDashboardController < ApplicationController
  include RequireModule
  requires_module :action_game

  def show
    @current_timeslot = Aktion.current_timeslot
    @current_aktion = Aktion.for_active_slot(Current.user)
    @profile = Current.user.action_game_profile!
    @today_aktions = Current.user.aktions.today.by_timeslot

    timezone = Current.user.timezone
    @day_grid = Aktion.todays_grid(timezone)
    @day_map = Aktion.day_map(Current.user, timezone)
    @has_night_actions = @day_map.keys.any? { |ts| ts.in_time_zone(timezone).hour < 6 }

    if params[:timeslot].present? && @profile.expert?
      ts = Time.zone.parse(params[:timeslot])
      existing = Current.user.aktions.find_by(timeslot: ts)
      if existing
        redirect_to aktion_path(existing) and return
      end
      @past_timeslot = ts
    end

    @last_aktion = Current.user.aktions.by_timeslot.first
    @continue = params[:continue].present? && @last_aktion.present?
  end
end
