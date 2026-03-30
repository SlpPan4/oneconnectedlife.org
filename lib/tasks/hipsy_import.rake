namespace :hipsy do
  desc "Sync attendees from Hipsy orders"
  task sync_attendees: :environment do
    service = HipsyService.new
    slug = ENV.fetch("HIPSY_ORG_SLUG", "ocl")
    orders = service.list_orders(slug)
    synced = 0

    orders["data"]&.each do |order|
      name = order["name"] || "#{order['first_name']} #{order['last_name']}".strip
      email = order["email"]
      phone = order["phone"]
      next if email.blank?

      participant = Participant.find_or_initialize_by(email: email)
      if participant.new_record?
        participant.assign_attributes(name: name, phone: phone, hipsy_order_id: order["id"]&.to_s)
        participant.save!
        puts "Created participant: #{name} (#{email})"
      else
        participant.update(phone: phone) if phone.present? && participant.phone.blank?
      end

      # Link to event session if we can match the hipsy event
      hipsy_event_id = order["event_id"]&.to_s
      next unless hipsy_event_id.present?

      session = EventSession.find_by(hipsy_event_id: hipsy_event_id)
      next unless session

      attendance = Attendance.find_or_initialize_by(participant: participant, event_session: session)
      if attendance.new_record?
        attendance.assign_attributes(source: "hipsy")
        attendance.save!
        synced += 1
      end
    end

    puts "\nSynced #{synced} attendances. #{Participant.count} participants total."
  end
end
