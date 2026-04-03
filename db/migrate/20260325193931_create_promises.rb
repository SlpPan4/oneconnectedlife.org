class CreatePromises < ActiveRecord::Migration[8.1]
  def change
    create_table :promises do |t|
      t.references :performer, null: false, foreign_key: { to_table: :users }
      t.references :customer, null: false, foreign_key: { to_table: :users }
      t.text :conditions_of_satisfaction, null: false
      t.text :so_that, null: false
      t.datetime :deadline, null: false
      t.string :status, null: false, default: "offered"
      t.text :decline_note
      t.text :fulfillment_note
      t.text :confirmation_note
      t.integer :cancel_proposed_by
      t.integer :renegotiation_proposed_by
      t.integer :version_number, null: false, default: 1
      t.datetime :deadline_reminded_at

      t.timestamps
    end

    add_index :promises, [ :performer_id, :status ]
    add_index :promises, [ :customer_id, :status ]
    add_index :promises, [ :status, :deadline ]

    create_table :promise_versions do |t|
      t.references :promise, null: false, foreign_key: true
      t.integer :version_number, null: false
      t.references :actor, null: false, foreign_key: { to_table: :users }
      t.string :action, null: false
      t.text :conditions_of_satisfaction
      t.text :so_that
      t.datetime :deadline
      t.text :note

      t.datetime :created_at, null: false
    end

    add_index :promise_versions, [ :promise_id, :version_number ], unique: true
  end
end
