class CreateReflections < ActiveRecord::Migration[8.0]
  def change
    create_table :reflections do |t|
      t.references :participant, null: false, foreign_key: true
      t.references :event_session, foreign_key: true, null: true
      t.string :author_type, null: false, default: "participant"  # participant, coach
      t.text :content, null: false
      t.datetime :submitted_at

      t.timestamps
    end
  end
end
