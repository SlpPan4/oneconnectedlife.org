class AddModuleKeyToEvents < ActiveRecord::Migration[8.0]
  def change
    add_column :events, :module_key, :string, default: "connection_games", null: false
  end
end
