class CreateWelcomeTeams < ActiveRecord::Migration[8.1]
  def change
    create_table :welcome_teams do |t|
      t.string :name, null: false
      t.integer :max_size, null: false, default: 2
      t.string :status, null: false, default: "active"

      t.timestamps
    end
  end
end
