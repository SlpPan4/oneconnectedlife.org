class CreateWelcomeResources < ActiveRecord::Migration[8.1]
  def change
    create_table :welcome_resources do |t|
      t.string :title, null: false
      t.string :url
      t.text :body
      t.string :kind, null: false
      t.integer :position
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
