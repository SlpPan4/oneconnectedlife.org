class WelcomeCheckInScheduler
  def initialize(user)
    @user = user
    @profile = user.welcome_profile
  end

  def due?
    return false unless @profile&.active?
    return false unless @user.has_phone_number?
    return false unless @user.active_welcome_partnership&.active?
    return false if @profile.quiet_hours?(Time.current.in_time_zone(@user.timezone))

    sent_today = @user.welcome_check_ins.today.count
    return false if sent_today >= @profile.check_ins_per_day

    !sent_in_current_interval?
  end

  private

  def sent_in_current_interval?
    interval_minutes = waking_minutes / @profile.check_ins_per_day
    return true if interval_minutes <= 0

    last_sent = @user.welcome_check_ins.today.maximum(:sent_at)
    return false if last_sent.nil?

    (Time.current - last_sent) < interval_minutes.minutes
  end

  def waking_minutes
    start_hour = @profile.waking_start_hour
    end_hour = @profile.waking_end_hour
    ((end_hour - start_hour) * 60).abs
  end
end
