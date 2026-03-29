namespace :videos do
  desc "Import videos from JSON file. Usage: rake videos:import FILE=path/to/file.json MODULE=education"
  task import: :environment do
    file = ENV.fetch("FILE", Rails.root.join("db/seeds/all_videos.json"))
    module_key = ENV.fetch("MODULE", "education")

    unless File.exist?(file)
      puts "File not found: #{file}"
      exit 1
    end

    puts "Importing videos from #{file} (module: #{module_key})..."
    result = VideoImportService.call(json_path: file, module_key: module_key)
    puts "Done. Total: #{result[:total]}, Created: #{result[:created]}, Skipped: #{result[:skipped]}"
  end
end
