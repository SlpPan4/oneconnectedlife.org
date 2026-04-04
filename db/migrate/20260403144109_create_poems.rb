class CreatePoems < ActiveRecord::Migration[8.1]
  def change
    create_table :poems do |t|
      t.string  :poem_type,       null: false
      t.string  :title,           null: false
      t.string  :slug,            null: false
      t.text    :full_text,       null: false

      # Original poem fields
      t.integer :number
      t.date    :date_written
      t.string  :location
      t.string  :collection_name
      t.text    :featured_lines

      # Curated poem fields
      t.string  :poet_name
      t.integer :year_written

      # Shared
      t.text    :epigraph
      t.string  :epigraph_attribution
      t.json    :tags, default: []
      t.integer :position

      t.timestamps
    end

    add_index :poems, :slug, unique: true
    add_index :poems, :poem_type
    add_index :poems, :number, unique: true, where: "number IS NOT NULL"
    add_index :poems, :poet_name
  end
end
