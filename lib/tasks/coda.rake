namespace :coda do
  desc "List all accessible Coda docs and their tables"
  task explore: :environment do
    service = CodaService.new

    puts "Fetching docs..."
    docs = service.list_docs

    docs.each do |doc|
      puts "\n== #{doc['name']} (#{doc['id']}) =="
      puts "   #{doc['browserLink']}"

      tables = service.list_tables(doc_id: doc["id"])
      tables.each do |table|
        cols = service.list_columns(doc_id: doc["id"], table_id: table["id"])
        col_names = cols.map { |c| c["name"] }.join(", ")
        row_count = table["rowCount"]
        puts "   Table: #{table['name']} (#{row_count} rows) — #{col_names}"
      end
    end
  end

  desc "Show rows from a specific Coda table"
  task :rows, [ :doc_id, :table_id ] => :environment do |_t, args|
    abort "Usage: rails coda:rows[DOC_ID,TABLE_ID]" unless args[:doc_id] && args[:table_id]

    service = CodaService.new
    rows = service.list_rows(doc_id: args[:doc_id], table_id: args[:table_id])

    rows.each_with_index do |row, i|
      puts "\n--- Row #{i + 1}: #{row['name']} ---"
      row["values"].each do |col_name, value|
        puts "  #{col_name}: #{value}"
      end
    end

    puts "\n#{rows.size} rows total"
  end

  desc "Import connection games from Coda's Connection Games Manual"
  task import_connection_games: :environment do
    doc_id = "Ed_xjsAhYQ"
    table_id = "grid--OOlJkaIgO"

    service = CodaService.new
    cols = service.list_columns(doc_id: doc_id, table_id: table_id)
    col_map = cols.to_h { |c| [ c["id"], c["name"] ] }

    rows = service.list_rows(doc_id: doc_id, table_id: table_id)
    puts "Found #{rows.size} games in Coda"

    complexity_map = {
      "Simple" => "simple", "Medium" => "medium",
      "Complex" => "complex", "Very Complex" => "very_complex"
    }
    importance_map = {
      "Foundational" => "foundational", "Core" => "core",
      "Important" => "important", "Good" => "good", "Optional" => "optional"
    }
    spiciness_map = {
      "Mild" => "mild", "Medium" => "medium", "Spicy" => "spicy", "Hot" => "hot"
    }

    rows.each_with_index do |row, i|
      named = row["values"].transform_keys { |k| col_map[k] || k }

      game = ConnectionGame.find_or_initialize_by(name: named["Name"])
      game.assign_attributes(
        description: named["Description"].presence,
        rules: named["Rules of the Game"].presence,
        why_we_play: named["Why we play it"].presence,
        complexity: complexity_map[named["Complexity"]],
        importance: importance_map[named["Importance"]],
        intensity: spiciness_map[named["Spiciness"]],
        active: named["CG Status"] == "Active",
        wild_card: named["Name"] == "Wild Card",
        stewards: named["Stewards"].presence,
        coda_row_id: row["id"],
        position: i + 1
      )

      if game.save
        puts "  #{game.new_record? ? 'Created' : 'Updated'}: #{game.name}"
      else
        puts "  FAILED: #{game.name} — #{game.errors.full_messages.join(', ')}"
      end
    end

    puts "\nDone. #{ConnectionGame.count} games in database."
  end
end
