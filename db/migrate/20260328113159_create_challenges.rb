class CreateChallenges < ActiveRecord::Migration[8.1]
  def change
    create_table :challenges do |t|
      t.string :name, null: false
      t.text :description
      t.string :verification_key, null: false
      t.integer :target_count, null: false
      t.integer :success_threshold
      t.integer :duration_days, null: false
      t.text :reward_text
      t.boolean :recurring, default: false, null: false
      t.boolean :available, default: true, null: false

      t.timestamps
    end

    add_index :challenges, :verification_key, unique: true
  end
end
