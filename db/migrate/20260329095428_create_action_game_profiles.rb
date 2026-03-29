class CreateActionGameProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :action_game_profiles do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.integer :commit_length, default: 3, null: false
      t.integer :ticking_frequency, default: 0, null: false
      t.integer :bell_volume, default: 70, null: false
      t.integer :tick_volume, default: 20, null: false
      t.integer :warning_volume, default: 70, null: false

      t.timestamps
    end

  end
end
