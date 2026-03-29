class ChangeActionGameProfileDefaults < ActiveRecord::Migration[8.1]
  def change
    change_column_default :action_game_profiles, :commit_length, from: 3, to: 1
    change_column_default :action_game_profiles, :ticking_frequency, from: 0, to: 1
  end
end
