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

  def onboarding_tour_attrs
    return "" unless authenticated?
    phase = Current.user.onboarding_phase
    return "" if phase.blank?

    page = "#{controller_name}_#{action_name}"
    %( data-controller="onboarding-tour" data-onboarding-tour-phase-value="#{phase}" data-onboarding-tour-page-value="#{page}").html_safe
  end

  private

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
