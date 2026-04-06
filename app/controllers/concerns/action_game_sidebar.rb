module ActionGameSidebar
  extend ActiveSupport::Concern

  included do
    before_action :load_day_sidebar_data
  end

  private

  def load_day_sidebar_data
    @show_day_sidebar = true
    @profile ||= Current.user.action_game_profile!
    timezone = Current.user.timezone
    @day_grid = Aktion.todays_grid(timezone)
    @day_map = Aktion.day_map(Current.user, timezone)
    @has_night_actions = @day_map.keys.any? { |ts| ts.in_time_zone(timezone).hour < 6 }
  end
end
