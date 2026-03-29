class AddAllowLateCommitToActionGameProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :action_game_profiles, :allow_late_commit, :boolean, default: false, null: false
  end
end
