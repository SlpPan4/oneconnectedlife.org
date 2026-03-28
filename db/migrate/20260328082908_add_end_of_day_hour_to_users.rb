class AddEndOfDayHourToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :end_of_day_hour, :integer, default: 18, null: false
  end
end
