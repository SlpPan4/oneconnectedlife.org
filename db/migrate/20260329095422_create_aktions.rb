class CreateAktions < ActiveRecord::Migration[8.1]
  def change
    create_table :aktions do |t|
      t.references :user, null: false, foreign_key: true
      t.datetime :timeslot, null: false
      t.string :focus
      t.boolean :choice_confirmed, default: false, null: false
      t.boolean :completed, default: false, null: false
      t.text :review_notes
      t.json :break_activities

      t.timestamps
    end

    add_index :aktions, [ :user_id, :timeslot ], unique: true
  end
end
