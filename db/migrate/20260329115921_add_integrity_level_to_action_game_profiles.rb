class AddIntegrityLevelToActionGameProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :action_game_profiles, :integrity_level, :string, default: "practitioner", null: false
  end
end
