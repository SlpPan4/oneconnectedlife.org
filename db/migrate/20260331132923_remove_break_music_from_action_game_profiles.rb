class RemoveBreakMusicFromActionGameProfiles < ActiveRecord::Migration[8.1]
  def change
    remove_column :action_game_profiles, :break_music_enabled, :boolean, default: true
  end
end
