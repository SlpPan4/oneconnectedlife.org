class WelcomeStatsCalculator
  def initialize(user)
    @user = user
    @partnership = user.active_welcome_partnership
  end

  def call
    return nil unless @partnership

    partner = @partnership.partner_for(@user)
    since = 7.days.ago

    my_check_ins = @user.welcome_check_ins.where("sent_at > ?", since)
    partner_check_ins = partner.welcome_check_ins.where("sent_at > ?", since)

    my_sent = my_check_ins.count
    my_responded = my_check_ins.responded.count
    partner_sent = partner_check_ins.count
    partner_responded = partner_check_ins.responded.count

    total_sent = my_sent + partner_sent
    total_responded = my_responded + partner_responded

    {
      avg_score: my_check_ins.responded.average(:score)&.round(1) || "–",
      check_in_count: my_sent,
      personal_response_rate: my_sent > 0 ? (my_responded * 100.0 / my_sent).round : 0,
      team_response_rate: total_sent > 0 ? (total_responded * 100.0 / total_sent).round : 0
    }
  end
end
