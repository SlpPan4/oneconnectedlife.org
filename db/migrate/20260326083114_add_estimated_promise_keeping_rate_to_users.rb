class AddEstimatedPromiseKeepingRateToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :estimated_promise_keeping_rate, :integer
  end
end
