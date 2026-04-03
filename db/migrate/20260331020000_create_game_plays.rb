class CreateGamePlays < ActiveRecord::Migration[8.0]
  def change
    create_table :game_plays do |t|
      t.references :participant, null: false, foreign_key: true
      t.references :connection_game, null: false, foreign_key: true
      t.references :event_session, foreign_key: true, null: true

      t.timestamps
    end

    add_index :game_plays, [ :participant_id, :connection_game_id, :event_session_id ],
              unique: true, name: "index_game_plays_uniqueness"
  end
end
