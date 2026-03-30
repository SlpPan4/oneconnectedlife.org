class MergeBellAndWarningVolumeIntoAlertsVolume < ActiveRecord::Migration[8.1]
  def change
    add_column :action_game_profiles, :alerts_volume, :integer, default: 70, null: false
    reversible do |dir|
      dir.up do
        execute "UPDATE action_game_profiles SET alerts_volume = bell_volume"
      end
    end
    remove_column :action_game_profiles, :bell_volume, :integer, default: 70, null: false
    remove_column :action_game_profiles, :warning_volume, :integer, default: 70, null: false
  end
end
