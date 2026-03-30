class CreateModuleSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :module_settings do |t|
      t.string :module_key
      t.string :visibility
      t.string :access_type
      t.string :name
      t.string :description
      t.string :color

      t.timestamps
    end
    add_index :module_settings, :module_key, unique: true
  end
end
