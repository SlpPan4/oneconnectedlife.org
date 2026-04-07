module WelcomeDashboardHelper
  def score_badge_style(score)
    return ["background-color: #E5E3EB", "text-gray-500"] if score.nil?

    case score
    when 8..10   then ["background-color: #82BD94", "text-white"]
    when 5..7    then ["background-color: #AAD2AB", "text-green-900"]
    when 2..4    then ["background-color: #CEDBD5", "text-green-900"]
    when -1..1   then ["background-color: #E5E3EB", "text-gray-700"]
    when -4..-2  then ["background-color: #F5E4A9", "text-gray-800"]
    when -7..-5  then ["background-color: #EAC292", "text-gray-800"]
    else              ["background-color: #E9B8B6", "text-gray-800"] # -10..-8
    end
  end

  def format_score(score)
    return "–" if score.nil?
    return "0" if score == 0
    score > 0 ? "+#{score}" : score.to_s
  end

  def format_check_in_time(time)
    return nil if time.nil?
    user_time(time)
  end

  def check_in_date_label(date)
    today = Date.current
    case date
    when today        then "Today"
    when today - 1    then "Yesterday"
    else                   date.strftime("%a, %b %-d")
    end
  end
end
