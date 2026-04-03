class CreateProfileWidgets < ActiveRecord::Migration[8.1]
  def change
    create_table :profile_widgets do |t|
      t.references :user, null: false, foreign_key: true
      t.string :widget_key
      t.integer :position
      t.boolean :enabled, default: true, null: false

      t.timestamps
    end
    add_index :profile_widgets, [ :user_id, :widget_key ], unique: true
  end
end
