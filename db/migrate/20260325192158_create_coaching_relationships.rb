class CreateCoachingRelationships < ActiveRecord::Migration[8.1]
  def change
    create_table :customer_relationships do |t|
      t.references :customer, null: false, foreign_key: { to_table: :users }
      t.references :performer, null: false, foreign_key: { to_table: :users }
      t.string :status, null: false, default: "pending"
      t.string :initiated_by, null: false
      t.integer :missed_confirmations, null: false, default: 0
      t.datetime :probation_at
      t.datetime :suspended_at

      t.timestamps
    end

    add_index :customer_relationships, [ :customer_id, :performer_id ], unique: true
  end
end
