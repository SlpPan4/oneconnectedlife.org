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

  desc "Sync attendees from Ticket Tailor orders"
  task sync_attendees: :environment do
    service = TicketTailorService.new
    orders = service.list_orders
    synced = 0

    orders["data"]&.each do |order|
      next unless order["status"] == "completed"

      buyer = order["buyer_details"]
      name = buyer["name"] || "#{buyer['first_name']} #{buyer['last_name']}".strip
      email = buyer["email"]
      phone = buyer["phone"]
      next if email.blank?

      participant = Participant.find_or_initialize_by(email: email)
      if participant.new_record?
        participant.assign_attributes(name: name, phone: phone, ticket_tailor_order_id: order["id"])
        participant.save!
        puts "Created participant: #{name} (#{email})"
      else
        participant.update(phone: phone) if phone.present? && participant.phone.blank?
      end

      # Link to event sessions via issued tickets
      order["line_items"]&.each do |item|
        next unless item["type"] == "ticket"

        event_id = item.dig("event_id") || order["event_id"]
        next unless event_id

        session = EventSession.find_by(ticket_tailor_event_id: event_id)
        next unless session

        attendance = Attendance.find_or_initialize_by(participant: participant, event_session: session)
        if attendance.new_record?
          attendance.assign_attributes(source: "ticket_tailor")
          attendance.save!
          synced += 1
        end
      end
    end

    puts "\nSynced #{synced} attendances. #{Participant.count} participants total."
  end
end
