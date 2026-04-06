class CreateWelcomeProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :welcome_profiles do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.integer :check_ins_per_day, null: false, default: 3
      t.string :quiet_start, default: "22:00"
      t.string :quiet_end, default: "08:00"
      t.boolean :active, null: false, default: true

      t.timestamps
    end
  end
end
