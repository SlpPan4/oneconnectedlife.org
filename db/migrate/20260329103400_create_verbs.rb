class CreateVerbs < ActiveRecord::Migration[8.1]
  def change
    create_table :verbs do |t|
      t.string :name, null: false
      t.references :parent, foreign_key: { to_table: :verbs }
      t.references :user, foreign_key: true

      t.timestamps
    end

    add_index :verbs, [ :name, :parent_id ], unique: true
    add_reference :aktions, :verb, foreign_key: true
  end
end
