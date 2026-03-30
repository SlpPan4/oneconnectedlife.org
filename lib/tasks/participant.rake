namespace :participant do
  desc "Delete a participant and all their data (GDPR). Usage: rake participant:delete EMAIL=email@example.com"
  task delete: :environment do
    email = ENV["EMAIL"]
    abort "Usage: rake participant:delete EMAIL=email@example.com" if email.blank?

    participant = Participant.find_by(email: email)
    abort "No participant found with email: #{email}" unless participant

    puts "Deleting participant: #{participant.name} (#{participant.email})"
    puts "  Attendances: #{participant.attendances.count}"
    puts "  Reflections: #{participant.reflections.count}"
    puts "  Game plays: #{participant.game_plays.count}"

    participant.destroy!
    puts "Done. All data deleted."
  end
end
