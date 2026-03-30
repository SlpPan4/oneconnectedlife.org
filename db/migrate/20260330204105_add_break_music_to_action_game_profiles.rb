class AddBreakMusicToActionGameProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :action_game_profiles, :break_music_enabled, :boolean, default: true, null: false
  end
end
