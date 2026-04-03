class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email_address, null: false
      t.string :password_digest, null: false
      t.string :name, null: false
      t.boolean :admin, null: false, default: false
      t.boolean :bot, null: false, default: false
      t.boolean :onboarding_completed, null: false, default: false
      t.string :provider
      t.string :uid

      t.timestamps
    end
    add_index :users, :email_address, unique: true
    add_index :users, [ :provider, :uid ], unique: true
  end
end
