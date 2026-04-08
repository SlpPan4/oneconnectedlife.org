class CreateMissingManualEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :missing_manual_entries do |t|
      t.references :user, null: false, foreign_key: true
      t.references :missing_manual_question, null: false, foreign_key: true
      t.text :answer
      t.integer :importance
      t.json :contexts, default: []
      t.integer :privacy, default: 0, null: false

      t.timestamps
    end

    add_index :missing_manual_entries,
              [:user_id, :missing_manual_question_id],
              unique: true,
              name: "index_mm_entries_on_user_and_question"
  end
end
