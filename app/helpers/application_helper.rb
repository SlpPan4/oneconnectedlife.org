module ApplicationHelper
  def format_datetime(dt)
    return nil unless dt

    dt.in_time_zone.strftime("%b %d, %Y %l:%M %p %Z")
  end

  def format_datetime_long(dt)
    return nil unless dt

    dt.in_time_zone.strftime("%B %d, %Y at %l:%M %p %Z")
  end

  def format_date(dt)
    return nil unless dt

    dt.in_time_zone.strftime("%b %d, %Y")
  end

  def format_time_short(dt)
    return nil unless dt

    dt.in_time_zone.strftime("%b %d %l:%M%p %Z")
  end

  def onboarding_tour_attrs
    return "" unless authenticated?
    phase = Current.user.onboarding_phase
    return "" if phase.blank?

    page = "#{controller_name}_#{action_name}"
    %( data-controller="onboarding-tour" data-onboarding-tour-phase-value="#{phase}" data-onboarding-tour-page-value="#{page}").html_safe
  end
end
