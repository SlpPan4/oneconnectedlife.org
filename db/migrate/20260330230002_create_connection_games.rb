class CreateConnectionGames < ActiveRecord::Migration[8.1]
  def change
    create_table :connection_games do |t|
      t.string :name, null: false
      t.text :description
      t.text :rules
      t.text :haiku
      t.text :why_we_play
      t.string :connection_level  # source, self, other, group, world
      t.string :intensity         # mild, medium, spicy, hot
      t.string :domain            # personal, interpersonal, transpersonal
      t.string :complexity        # simple, medium, complex, very_complex
      t.string :importance        # foundational, core, important, good, optional
      t.boolean :wild_card, default: false, null: false
      t.boolean :active, default: true, null: false
      t.boolean :online, default: false, null: false
      t.integer :position
      t.text :aliases
      t.integer :group_size_min
      t.integer :group_size_max
      t.string :stewards          # comma-separated facilitator names
      t.string :coda_row_id       # for syncing back to Coda

      t.timestamps
    end

    add_index :connection_games, :name, unique: true
  end
end
