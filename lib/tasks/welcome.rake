namespace :welcome do
  desc "Seed Welcome What Is test data: users, teams, memberships, check-ins"
  task seed: :environment do
    puts "Seeding Welcome What Is data..."

    # ── Users ──
    users_data = [
      { email: "mihai.banulescu@gmail.com", name: "Mihai Banulescu", timezone: "Europe/Amsterdam" },
      { email: "michel@example.com", name: "Michel Nguyen", timezone: "America/New_York" },
      { email: "adriel@example.com", name: "Adriel Santos", timezone: "America/Los_Angeles" },
      { email: "sierra@example.com", name: "Sierra Johnson", timezone: "America/Chicago" },
      { email: "niko@example.com", name: "Niko Papadopoulos", timezone: "Europe/Athens" }
    ]

    users = users_data.map do |data|
      user = User.find_or_create_by!(email_address: data[:email]) do |u|
        u.name = data[:name]
        u.password = "password123"
        u.onboarding_completed = true
        u.timezone = data[:timezone]
        u.phone_number = "+1555#{rand(1_000_000..9_999_999)}"
      end

      # Ensure Welcome module registration
      user.module_registrations.find_or_create_by!(module_key: "welcome") do |r|
        r.status = "active"
        r.enabled_at = Time.current
      end

      # Ensure phone is verified
      unless user.phone_verified?
        user.update!(phone_number: "+1555#{rand(1_000_000..9_999_999)}") unless user.phone_number.present?
        user.phone_verifications.find_or_create_by!(phone_number: user.phone_number) do |pv|
          pv.code = "000000"
          pv.sent_at = Time.current
          pv.expires_at = 1.year.from_now
          pv.verified_at = Time.current
        end
      end

      # Ensure Welcome profile
      user.welcome_profile || user.create_welcome_profile!(
        check_ins_per_day: rand(3..10),
        active: true
      )

      puts "  User: #{user.name} (#{user.email_address})"
      user
    end

    mihai, michel, adriel, sierra, niko = users

    # ── Teams ──
    duo = WelcomeTeam.find_or_create_by!(name: "Mihai-Michel") do |t|
      t.max_size = 2
      t.status = "active"
    end

    quad = WelcomeTeam.find_or_create_by!(name: "Mihai-Adriel-Sierra-Niko") do |t|
      t.max_size = 4
      t.status = "active"
    end

    # ── Memberships ──
    { duo => [ mihai, michel ], quad => [ mihai, adriel, sierra, niko ] }.each do |team, members|
      members.each do |member|
        team.welcome_team_memberships.find_or_create_by!(user: member) do |m|
          m.role = member == members.first ? "admin" : "member"
          m.status = "active"
        end
      end
      puts "  Team: #{team.name} (#{team.active_members.count} members)"
    end

    # ── Check-ins ──
    rng = Random.new(42)
    dates = [ Date.current, Date.current - 1, Date.current - 2 ]
    descriptions = [
      "Feeling anxious about the week ahead",
      "Calm and centered this morning",
      "Frustrated with a conversation",
      "Grateful for a good night's sleep",
      "Restless, can't focus",
      "Peaceful after a walk",
      "Overwhelmed by tasks",
      "Excited about a new idea",
      "Sad, missing someone",
      "Content, things are flowing",
      "Irritated by small things",
      "Hopeful about the future",
      "Tired but satisfied",
      "Nervous about a meeting",
      "Joyful, feeling connected"
    ]

    total_created = 0

    users.each do |user|
      profile = user.welcome_profile
      per_day = profile.check_ins_per_day

      dates.each do |date|
        missed_index = rng.rand(per_day) # 0 or 1 missed per day
        should_miss = rng.rand(2) == 0 # 50% chance of a miss

        per_day.times do |i|
          hour = 8 + ((14.0 / per_day) * i).round + rng.rand(0..1)
          hour = [ hour, 21 ].min
          minute = rng.rand(0..59)
          sent_at = date.in_time_zone(user.timezone).change(hour: hour, min: minute).utc

          is_missed = should_miss && i == missed_index

          check_in = user.welcome_check_ins.create!(
            sent_at: sent_at,
            responded_at: is_missed ? nil : sent_at + rng.rand(1..45).minutes,
            score: is_missed ? nil : rng.rand(-10..10),
            description: is_missed ? nil : descriptions.sample(random: rng),
            welcomed: is_missed ? false : rng.rand(3) > 0
          )
          total_created += 1
        end
      end
    end

    puts "  Created #{total_created} check-ins across #{dates.size} days"
    puts "Done!"
  end

  desc "Migrate active WelcomePartnerships into WelcomeTeams"
  task migrate_partnerships: :environment do
    migrated = 0
    skipped = 0

    WelcomePartnership.active.find_each do |wp|
      user = wp.user
      partner = wp.partner
      name = [user, partner].map { |u| u.name.split.first }.sort.join("-")

      # Skip if both users already share a team
      shared_team_ids = user.welcome_teams.pluck(:id) & partner.welcome_teams.pluck(:id)
      if shared_team_ids.any?
        puts "  Skip: #{user.name} & #{partner.name} already share team #{shared_team_ids.first}"
        skipped += 1
        next
      end

      team = WelcomeTeam.create!(name: name, max_size: 2, status: "active")
      team.welcome_team_memberships.create!(user: user, role: "admin", status: "active")
      team.welcome_team_memberships.create!(user: partner, role: "member", status: "active")

      puts "  Migrated: #{name} (partnership ##{wp.id} → team ##{team.id})"
      migrated += 1
    end

    puts "Done! Migrated: #{migrated}, Skipped: #{skipped}"
  end
end
