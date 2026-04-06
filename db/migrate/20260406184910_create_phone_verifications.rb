class CreatePhoneVerifications < ActiveRecord::Migration[8.1]
  def change
    create_table :phone_verifications do |t|
      t.references :user, null: false, foreign_key: true
      t.string :phone_number, null: false
      t.string :code, null: false
      t.datetime :sent_at, null: false
      t.datetime :verified_at
      t.datetime :expires_at, null: false

      t.timestamps
    end

    add_index :phone_verifications, [:user_id, :phone_number]
  end
end
