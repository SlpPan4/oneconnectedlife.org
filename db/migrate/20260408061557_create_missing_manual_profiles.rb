class CreateMissingManualProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :missing_manual_profiles do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.integer :questions_per_page, default: 1, null: false
      t.integer :manual_title_style, default: 0, null: false

      t.timestamps
    end
  end
end
