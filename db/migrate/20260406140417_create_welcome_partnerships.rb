class CreateWelcomePartnerships < ActiveRecord::Migration[8.1]
  def change
    create_table :welcome_partnerships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :partner, null: false, foreign_key: { to_table: :users }
      t.string :status, null: false, default: "pending"

      t.timestamps
    end
  end
end
