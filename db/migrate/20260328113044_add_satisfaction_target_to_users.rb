class AddSatisfactionTargetToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :satisfaction_target, :integer, default: 85, null: false
  end
end
