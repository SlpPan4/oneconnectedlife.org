class AddVisibleToModuleRegistrations < ActiveRecord::Migration[8.1]
  def change
    add_column :module_registrations, :visible, :boolean, default: true, null: false
  end
end
