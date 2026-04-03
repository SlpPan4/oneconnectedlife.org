class CreateChallengeEnrollments < ActiveRecord::Migration[8.1]
  def change
    create_table :challenge_enrollments do |t|
      t.references :user, null: false, foreign_key: true
      t.references :challenge, null: false, foreign_key: true
      t.datetime :accepted_at, null: false
      t.datetime :ends_at, null: false
      t.string :status, default: "active", null: false
      t.json :progress_data

      t.timestamps
    end

    add_index :challenge_enrollments, [ :user_id, :challenge_id, :status ], name: "idx_enrollments_user_challenge_status"
  end
end
