class CreateEventsAndEventSessions < ActiveRecord::Migration[8.0]
  def change
    create_table :events do |t|
      t.string :title, null: false
      t.text :description
      t.string :location
      t.string :event_type, default: "standalone" # recurring, workshop, standalone
      t.string :status, default: "draft"          # draft, published, cancelled
      t.string :image_url
      t.string :ticket_tailor_series_id
      t.string :hipsy_event_slug
      t.string :timezone

      t.timestamps
    end

    create_table :event_sessions do |t|
      t.references :event, null: false, foreign_key: true
      t.string :title
      t.datetime :starts_at, null: false
      t.datetime :ends_at
      t.string :location
      t.string :ticket_tailor_event_id
      t.string :hipsy_event_id
      t.string :status, default: "scheduled" # scheduled, completed, cancelled

      t.timestamps
    end
  end
end
