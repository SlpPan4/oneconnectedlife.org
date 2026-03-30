namespace :ticket_tailor do
  desc "Import events from Ticket Tailor into the local database"
  task import: :environment do
    service = TicketTailorService.new
    events_response = service.list_events

    events_by_series = events_response["data"].group_by { |e| e["event_series_id"] }

    events_by_series.each do |series_id, occurrences|
      first = occurrences.first
      event_name = first["name"] || "Untitled"

      event = Event.find_or_initialize_by(ticket_tailor_series_id: series_id)
      if event.new_record?
        event.assign_attributes(
          title: event_name,
          module_key: "connection_games",
          status: "published",
          timezone: first.dig("start", "timezone")
        )
        event.save!
        puts "Created event: #{event_name} (#{series_id})"
      else
        puts "Found existing event: #{event_name} (#{series_id})"
      end

      occurrences.each do |occ|
        session = event.event_sessions.find_or_initialize_by(ticket_tailor_event_id: occ["id"])
        if session.new_record?
          session.assign_attributes(
            starts_at: Time.parse(occ.dig("start", "iso")),
            ends_at: Time.parse(occ.dig("end", "iso")),
            status: Time.parse(occ.dig("start", "iso")) < Time.current ? "completed" : "scheduled"
          )
          session.save!
          puts "  Added session: #{occ['id']} — #{occ.dig('start', 'formatted')}"
        else
          puts "  Skipped existing session: #{occ['id']}"
        end
      end
    end

    puts "\nDone. #{Event.count} events, #{EventSession.count} sessions total."
  end
end
