class CreateMissingManualQuestions < ActiveRecord::Migration[8.1]
  def change
    create_table :missing_manual_questions do |t|
      t.string :category, null: false
      t.text :text, null: false
      t.integer :position, default: 0, null: false
      t.integer :default_importance, default: 3, null: false
      t.json :default_contexts, default: []
      t.integer :visibility, default: 0, null: false
      t.references :creator, null: true, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :missing_manual_questions, [:category, :position]
    add_index :missing_manual_questions, :visibility
  end
end
