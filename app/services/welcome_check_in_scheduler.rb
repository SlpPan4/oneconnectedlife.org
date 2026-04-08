require "digest"

class WelcomeCheckInScheduler
  MIN_GAP_MINUTES = 60

  # Width of the displayed delivery window. Must match the WelcomeCheckInJob
  # recurring tick (config/recurring.yml: "*/10 * * * *") so the window is the
  # tightest range that always contains the actual delivery instant.
  BUCKET_MINUTES = 10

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

  # Returns today's check-in slots in order, each as a hash with:
  #   :bucket_start_minute / :bucket_end_minute — minute-of-day window
  #     (BUCKET_MINUTES wide) that contains the actual delivery instant
  #   :sent_at — Time the matching check-in was actually delivered, or nil
  #     if the slot is still pending
  #
  # Pending slots are shown as a window because the exact delivery instant
  # depends on the WelcomeCheckInJob recurring tick. Once a check-in has been
  # delivered, the slot exposes the precise sent_at instead.
  #
  # Sent check-ins are matched to slots positionally (Nth sent ↔ Nth slot).
  def todays_slots
    in_user_timezone do
      return [] unless @profile&.active?

      minutes = scheduled_times_for_today
      sent_times = @user.welcome_check_ins.today.order(:sent_at).pluck(:sent_at)

      minutes.each_with_index.map do |min, i|
        bucket_start = (min / BUCKET_MINUTES) * BUCKET_MINUTES
        {
          bucket_start_minute: bucket_start,
          bucket_end_minute: bucket_start + BUCKET_MINUTES,
          sent_at: sent_times[i]
        }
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

  def next_scheduled_minute(sent_today)
    times = scheduled_times_for_today
    return nil if sent_today >= times.length

    times[sent_today]
  end

  # Deterministic-random times seeded by date + user_id.
  # Stable across processes, deploys, and container restarts within a day.
  # NOTE: do NOT use String#hash for seeding — Ruby salts it with a per-process
  # random seed, so the "deterministic" schedule would silently change on every
  # Puma restart. SHA256 gives a stable integer.
  def scheduled_times_for_today
    rng = Random.new(seed_for_today)

    start_min = @profile.waking_start_hour * 60
    end_min = @profile.waking_end_hour * 60
    count = @profile.check_ins_per_day

    pick_random_times(rng, start_min, end_min, count)
  end

  def seed_for_today
    Digest::SHA256.hexdigest("#{Date.current}-#{@user.id}").to_i(16)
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
