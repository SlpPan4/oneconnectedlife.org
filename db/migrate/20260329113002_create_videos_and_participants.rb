class CreateVideosAndParticipants < ActiveRecord::Migration[8.1]
  def change
    create_table :videos do |t|
      t.string :youtube_id, null: false
      t.string :title, null: false
      t.text :description
      t.datetime :published_at
      t.date :recorded_on
      t.integer :duration_seconds

      t.timestamps
    end
    add_index :videos, :youtube_id, unique: true
    add_index :videos, :recorded_on

    create_table :participants do |t|
      t.string :name, null: false
      t.references :user, foreign_key: true

      t.timestamps
    end
    add_index :participants, :name, unique: true

    create_table :video_participants do |t|
      t.references :video, null: false, foreign_key: true
      t.references :participant, null: false, foreign_key: true
      t.string :role, null: false, default: "participant"

      t.timestamps
    end
    add_index :video_participants, [ :video_id, :participant_id ], unique: true

    create_table :video_modules do |t|
      t.references :video, null: false, foreign_key: true
      t.string :module_key, null: false

      t.timestamps
    end
    add_index :video_modules, [ :video_id, :module_key ], unique: true
  end
end
