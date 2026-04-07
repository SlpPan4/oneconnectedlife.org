class ActionDashboardController < ApplicationController
  include RequireModule
  include ActionGameSidebar
  requires_module :action_game

  def show
    @current_timeslot = Aktion.current_timeslot
    @current_aktion = Aktion.for_active_slot(Current.user)
    @today_aktions = Current.user.aktions.today.by_timeslot

    if params[:timeslot].present?
      ts = Time.zone.parse(params[:timeslot])
      # Experts can target any timeslot. Everyone can target the next slot
      # (used by "Start Next" on the relax form).
      if @profile.expert? || ts == Aktion.next_timeslot
        existing = Current.user.aktions.find_by(timeslot: ts)
        if existing
          redirect_to aktion_path(existing) and return
        end
        @past_timeslot = ts
      end
    end

    @last_aktion = Current.user.aktions.by_timeslot.first
    @continue = params[:continue].present? && @last_aktion.present?
  end
end
