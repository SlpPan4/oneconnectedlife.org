class CreateMissingManualShares < ActiveRecord::Migration[8.1]
  def change
    create_table :missing_manual_shares do |t|
      t.references :owner, null: false, foreign_key: { to_table: :users }
      t.references :recipient, null: false, foreign_key: { to_table: :users }
      t.string :context, null: false

      t.timestamps
    end

    add_index :missing_manual_shares,
              [:owner_id, :recipient_id, :context],
              unique: true,
              name: "index_mm_shares_on_owner_recipient_context"
  end
end
