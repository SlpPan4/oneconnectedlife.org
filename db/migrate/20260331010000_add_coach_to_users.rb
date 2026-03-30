class AddCoachToUsers < ActiveRecord::Migration[8.0]
  def change
    add_reference :users, :coach, foreign_key: { to_table: :users }, null: true
  end
end
