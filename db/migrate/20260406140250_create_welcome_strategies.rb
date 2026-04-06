class CreateWelcomeStrategies < ActiveRecord::Migration[8.1]
  def change
    create_table :welcome_strategies do |t|
      t.references :user, null: false, foreign_key: true
      t.string :strategy_key, null: false
      t.string :category, null: false
      t.string :custom_text
      t.integer :position, null: false, default: 0

      t.timestamps
    end

    add_index :welcome_strategies, %i[user_id strategy_key], unique: true
  end
end
