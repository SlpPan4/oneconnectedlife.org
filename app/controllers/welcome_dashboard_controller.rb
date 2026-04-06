class WelcomeDashboardController < ApplicationController
  include RequireModule
  requires_module :welcome

  def show
    @profile = Current.user.welcome_profile
    @partnership = Current.user.active_welcome_partnership
    @check_ins = Current.user.welcome_check_ins.recent.includes(:user)
    @stats = WelcomeStatsCalculator.new(Current.user).call if @partnership
  end
end
