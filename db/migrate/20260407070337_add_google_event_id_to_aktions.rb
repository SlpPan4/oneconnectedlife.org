class AddGoogleEventIdToAktions < ActiveRecord::Migration[8.1]
  def change
    add_column :aktions, :google_event_id, :string
  end
end
