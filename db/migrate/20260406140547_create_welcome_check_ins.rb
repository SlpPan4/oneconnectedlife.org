class CreateWelcomeCheckIns < ActiveRecord::Migration[8.1]
  def change
    create_table :welcome_check_ins do |t|
      t.references :user, null: false, foreign_key: true
      t.string :token, null: false
      t.datetime :sent_at, null: false
      t.datetime :responded_at
      t.integer :score
      t.text :description
      t.boolean :welcomed, null: false, default: false
      t.string :strategy_shown

      t.timestamps
    end

    add_index :welcome_check_ins, :token, unique: true
    add_index :welcome_check_ins, %i[user_id sent_at]
  end
end
