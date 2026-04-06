class CreateWelcomeTeamMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :welcome_team_memberships do |t|
      t.references :welcome_team, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :role, null: false, default: "member"
      t.string :status, null: false, default: "active"

      t.timestamps
    end

    add_index :welcome_team_memberships, [ :welcome_team_id, :user_id ], unique: true
  end
end
