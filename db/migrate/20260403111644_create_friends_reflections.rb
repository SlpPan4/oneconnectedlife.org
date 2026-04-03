class CreateFriendsReflections < ActiveRecord::Migration[8.1]
  def change
    create_table :friends_reflections do |t|
      t.references :user, null: false, foreign_key: true
      t.text :content, null: false
      t.integer :week_number

      t.timestamps
    end
  end
end
