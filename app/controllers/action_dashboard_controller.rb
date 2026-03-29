class ActionDashboardController < ApplicationController
  include RequireModule
  requires_module :action_game

  def show
    @current_timeslot = Aktion.current_timeslot
    @current_aktion = Aktion.for_current_slot(Current.user)
    @profile = Current.user.action_game_profile!
    @recent_aktions = Current.user.aktions.by_timeslot.limit(10)
  end
end
