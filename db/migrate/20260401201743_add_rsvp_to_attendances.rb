class AddRsvpToAttendances < ActiveRecord::Migration[8.1]
  def change
    add_column :attendances, :rsvp, :string, default: "yes"
  end
end
