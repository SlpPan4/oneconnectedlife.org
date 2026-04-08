module ApplicationHelper
  # Render a time in the user's preferred 12h or 24h format.
  # Options:
  #   with_date: prepend "Mon D, "
  #   with_zone: append " %Z"
  def user_time(time, with_date: false, with_zone: false)
    return nil unless time

    fmt = time_format_string(with_date: with_date, with_zone: with_zone)
    time.in_time_zone.strftime(fmt)
  end

  def format_datetime(dt)
    return nil unless dt

    dt.in_time_zone.strftime("%b %d, %Y #{time_only_format} %Z")
  end

  def format_datetime_long(dt)
    return nil unless dt

    dt.in_time_zone.strftime("%B %d, %Y at #{time_only_format} %Z")
  end

  def format_date(dt)
    return nil unless dt

    dt.in_time_zone.strftime("%b %d, %Y")
  end

  def format_time_short(dt)
    return nil unless dt

    dt.in_time_zone.strftime("%b %d #{time_only_format} %Z")
  end

  # Render a minute-of-day window like "between 9:20 and 9:30" (24h) or
  # "between 9:20 AM and 9:30 AM" (12h), respecting the user's time format pref.
  def time_window_label(start_minute_of_day, end_minute_of_day)
    "between #{format_minute_of_day(start_minute_of_day)} and #{format_minute_of_day(end_minute_of_day)}"
  end

  def onboarding_tour_attrs
    return "" unless authenticated?
    phase = Current.user.onboarding_phase
    return "" if phase.blank?

    page = "#{controller_name}_#{action_name}"
    %( data-controller="onboarding-tour" data-onboarding-tour-phase-value="#{phase}" data-onboarding-tour-page-value="#{page}").html_safe
  end

  private

  # Format a minute-of-day integer (0-1439) per the user's time format preference.
  def format_minute_of_day(minute_of_day)
    hour = minute_of_day / 60
    minute = minute_of_day % 60
    if current_user_time_format == "24h"
      format("%02d:%02d", hour, minute)
    else
      Time.zone.parse(format("%02d:%02d", hour, minute)).strftime("%-l:%M %p")
    end
  end

  # Returns the bare time portion (no date, no zone) for the user's pref.
  def time_only_format
    current_user_time_format == "24h" ? "%H:%M" : "%l:%M %p"
  end

  def time_format_string(with_date:, with_zone:)
    parts = []
    parts << "%b %-d," if with_date
    parts << (current_user_time_format == "24h" ? "%H:%M" : "%-l:%M %p")
    parts << "%Z" if with_zone
    parts.join(" ")
  end

  def current_user_time_format
    Current.user&.time_format || "24h"
  end
end
