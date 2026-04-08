class AddUserToReflections < ActiveRecord::Migration[8.1]
  def up
    add_reference :reflections, :user, foreign_key: true, null: true

    # Backfill user_id from participant.user_id
    execute <<~SQL
      UPDATE reflections
         SET user_id = (
           SELECT participants.user_id
             FROM participants
            WHERE participants.id = reflections.participant_id
         )
    SQL

    # Drop any orphans (participant without user — shouldn't happen but be safe)
    execute "DELETE FROM reflections WHERE user_id IS NULL"

    change_column_null :reflections, :user_id, false
    change_column_null :reflections, :participant_id, true
  end

  def down
    change_column_null :reflections, :participant_id, false
    remove_reference :reflections, :user, foreign_key: true
  end
end
