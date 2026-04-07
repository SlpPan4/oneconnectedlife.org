class WelcomeCheckInScheduler
  MIN_GAP_MINUTES = 60

  def initialize(user)
    @user = user
    @profile = user.welcome_profile
  end

  def due?
    in_user_timezone do
      return false unless eligible?

      user_time = current_user_time
      return false if @profile.quiet_hours?(user_time)

      sent_today = today_count
      return false if sent_today >= @profile.check_ins_per_day
      return false if sent_too_recently?

      next_time = next_scheduled_minute(sent_today)
      return false unless next_time

      current_minute(user_time) >= next_time
    end
  end

  # Returns upcoming check-in times as Time objects in user's timezone (for dashboard display).
  # Each scheduled minute is rounded UP to the next :00 or :30 boundary because the
  # WelcomeCheckInJob recurring task fires on that cadence (cron 0,30 * * * *), so the
  # actual delivery time will be the next half-hour mark after the random scheduled minute.
  def upcoming_times
    in_user_timezone do
      return [] unless @profile&.active?

      user_time = current_user_time
      current_min = current_minute(user_time)
      sent = today_count
      times = scheduled_times_for_today

      (times[sent..] || []).filter_map do |min|
        delivery_min = round_up_to_job_tick(min)
        next if delivery_min < current_min

        user_time.beginning_of_day + delivery_min.minutes
      end
    end
  end

  private

  # Run a block with Time.zone scoped to the user's timezone, so Date.current,
  # Time.current.to_date, etc. all reflect the user's local "today" regardless
  # of the caller's ambient Time.zone (request → user TZ; recurring job → UTC).
  def in_user_timezone(&block)
    Time.use_zone(@user.timezone.presence || "UTC", &block)
  end

  def eligible?
    return false unless @profile&.active?
    return false unless @user.has_phone_number?
    return false unless @user.active_welcome_teams.exists? || @user.active_welcome_partnership&.active?

    true
  end

  def sent_too_recently?
    last_sent = @user.welcome_check_ins.today.maximum(:sent_at)
    last_sent && (Time.current - last_sent) < MIN_GAP_MINUTES.minutes
  end

  def today_count
    @user.welcome_check_ins.today.count
  end

  def current_user_time
    Time.current.in_time_zone(@user.timezone)
  end

  def current_minute(user_time)
    user_time.hour * 60 + user_time.min
  end

  # Round a minute-of-day UP to the next :00 or :30 (matching WelcomeCheckInJob cron 0,30 * * * *).
  def round_up_to_job_tick(minute_of_day)
    remainder = minute_of_day % 30
    remainder.zero? ? minute_of_day : minute_of_day + (30 - remainder)
  end

  def next_scheduled_minute(sent_today)
    times = scheduled_times_for_today
    return nil if sent_today >= times.length

    times[sent_today]
  end

  # Deterministic-random times seeded by date + user_id.
  # Same times on every 30-min poll within a day, different day-to-day and user-to-user.
  def scheduled_times_for_today
    seed = (Date.current.to_s + @user.id.to_s).hash
    rng = Random.new(seed)

    start_min = @profile.waking_start_hour * 60
    end_min = @profile.waking_end_hour * 60
    count = @profile.check_ins_per_day

    pick_random_times(rng, start_min, end_min, count)
  end

  def pick_random_times(rng, start_min, end_min, count)
    # Leave MIN_GAP_MINUTES buffer before quiet hours so the job has time to deliver
    usable_end = end_min - MIN_GAP_MINUTES
    range = usable_end - start_min
    return [] if range < MIN_GAP_MINUTES

    max_count = (range / MIN_GAP_MINUTES).to_i
    count = [count, max_count].min

    times = []
    attempts = 0

    while times.length < count && attempts < 200
      candidate = start_min + rng.rand(range)
      if times.all? { |t| (candidate - t).abs >= MIN_GAP_MINUTES }
        times << candidate
      end
      attempts += 1
    end

    times.sort
  end
end
