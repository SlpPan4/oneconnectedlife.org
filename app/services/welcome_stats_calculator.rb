class WelcomeStatsCalculator
  def initialize(user, team)
    @user = user
    @team = team
  end

  def call
    return nil unless @team

    since = 7.days.ago
    my_check_ins = @user.welcome_check_ins.where("sent_at > ?", since)

    teammate_ids = @team.active_members.pluck(:id)
    team_check_ins = WelcomeCheckIn.where(user_id: teammate_ids).where("sent_at > ?", since)

    my_sent = my_check_ins.count
    my_responded = my_check_ins.responded.count
    total_sent = team_check_ins.count
    total_responded = team_check_ins.responded.count

    {
      avg_score: my_check_ins.responded.average(:score)&.round(1) || "–",
      check_in_count: my_sent,
      personal_response_rate: my_sent > 0 ? (my_responded * 100.0 / my_sent).round : 0,
      team_response_rate: total_sent > 0 ? (total_responded * 100.0 / total_sent).round : 0
    }
  end
end
