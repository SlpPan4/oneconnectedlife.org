namespace :db do
  desc "Pull production SQLite database to local storage/"
  task :pull do
    target = "storage/production.sqlite3"
    puts "Downloading production database to #{target}..."
    sh "bin/kamal app exec 'cat /rails/storage/production.sqlite3' > #{target}"
    puts "Done. Open with: sqlite3 #{target}"
  end

  desc "Push local SQLite database to production (DESTRUCTIVE — replaces production data)"
  task :push do
    source = "storage/production.sqlite3"
    abort "#{source} not found. Run `rake db:pull` first to get a local copy." unless File.exist?(source)

    puts <<~WARNING

      ╔══════════════════════════════════════════════════════════════╗
      ║  WARNING: This will DESTROY the production database and     ║
      ║  replace it with #{source.ljust(42)}║
      ║                                                             ║
      ║  All production data will be permanently lost.              ║
      ║  There is no undo.                                          ║
      ╚══════════════════════════════════════════════════════════════╝

    WARNING

    print "Type 'yes destroy production' to continue: "
    confirmation = $stdin.gets.chomp
    abort "Aborted." unless confirmation == "yes destroy production"

    puts "Uploading #{source} to production..."
    sh "cat #{source} | bin/kamal app exec -i 'cat > /rails/storage/production.sqlite3'"
    puts "Done. You may want to restart the app: bin/kamal app boot"
  end
end
