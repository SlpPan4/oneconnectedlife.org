class CreateGoogleCalendarConnections < ActiveRecord::Migration[8.1]
  def change
    create_table :google_calendar_connections do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.text :refresh_token
      t.text :access_token
      t.datetime :token_expires_at
      t.string :google_email
      t.string :google_calendar_id
      t.string :scopes
      t.boolean :sync_enabled, null: false, default: true
      t.string :sync_status, null: false, default: "active"
      t.text :broken_reason
      t.datetime :last_synced_at

      t.timestamps
    end
  end
end
