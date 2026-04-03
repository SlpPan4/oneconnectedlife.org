class CreateAttendances < ActiveRecord::Migration[8.0]
  def change
    create_table :attendances do |t|
      t.references :participant, null: false, foreign_key: true
      t.references :event_session, null: false, foreign_key: true
      t.boolean :attended, default: false
      t.string :source  # ticket_tailor, hipsy, manual

      t.timestamps
    end

    add_index :attendances, [ :participant_id, :event_session_id ], unique: true
  end
end
