class CreateModuleRegistrations < ActiveRecord::Migration[8.1]
  def change
    create_table :module_registrations do |t|
      t.references :user, null: false, foreign_key: true
      t.string :module_key, null: false
      t.datetime :enabled_at, null: false
      t.string :status, null: false, default: "active"

      t.timestamps
    end

    add_index :module_registrations, [ :user_id, :module_key ], unique: true
  end
end
