module ActionTeamsHelper
  # Tailwind border-l-4 color class for the day grid stripe.
  def team_border_class(team)
    return "border-transparent" unless team
    "border-#{team.color}"
  end

  # Light bg + dark text badge classes (e.g. blue-500 → bg-blue-100 text-blue-700)
  def team_badge_classes(team)
    return "bg-gray-100 text-gray-500" unless team
    base = team.color.split("-").first
    "bg-#{base}-100 text-#{base}-700"
  end

  # A small colored dot used in pickers and labels.
  def team_dot(team, extra_classes: "")
    color = team ? "bg-#{team.color}" : "bg-gray-300"
    content_tag :span, "", class: "inline-block w-2.5 h-2.5 rounded-full #{color} #{extra_classes}".squish
  end
end
