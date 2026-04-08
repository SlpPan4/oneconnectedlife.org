class CreateActionTeams < ActiveRecord::Migration[8.1]
  def change
    create_table :action_teams do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :color, null: false
      t.integer :position, default: 0, null: false

      t.timestamps
    end

    add_index :action_teams, [ :user_id, :name ], unique: true
  end
end
