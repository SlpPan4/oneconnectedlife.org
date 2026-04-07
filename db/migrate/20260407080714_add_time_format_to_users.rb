class AddTimeFormatToUsers < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :time_format, :string

    # Backfill existing users based on their timezone
    User.reset_column_information
    User.find_each do |user|
      user.update_column(:time_format, User.default_time_format_for_timezone(user.timezone))
    end

    change_column_null :users, :time_format, false
  end

  def down
    remove_column :users, :time_format
  end
end
