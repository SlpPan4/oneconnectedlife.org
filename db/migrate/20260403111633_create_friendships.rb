class CreateFriendships < ActiveRecord::Migration[8.1]
  def change
    create_table :friendships do |t|
      t.references :user, null: false, foreign_key: true
      t.string :friend_name, null: false
      t.string :friend_phone, null: false
      t.string :status, null: false, default: "pending"
      t.datetime :last_check_in_at

      t.timestamps
    end
  end
end
