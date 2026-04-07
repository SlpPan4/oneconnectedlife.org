class WelcomeWeeklySummaryJob < ApplicationJob
  queue_as :default

  def perform
    WelcomePartnership.active.find_each do |partnership|
      [partnership.user, partnership.partner].each do |user|
        next unless user.has_phone_number?

        with_user_timezone(user) do
          team = user.active_welcome_teams.first
          next unless team

          stats = WelcomeStatsCalculator.new(user, team).call
          next unless stats

          partner = partnership.partner_for(user)
          message = build_message(user, partner, stats)

          SmsDeliveryService.new(
            to: user.phone_number,
            body: message,
            channel: :whatsapp
          ).deliver

          Rails.logger.info("[welcome] Sent weekly summary to #{user.email_address}")
        end
      rescue => e
        Rails.logger.error("[welcome] Failed weekly summary for user #{user.id}: #{e.message}")
      end
    end
  end

  private

  def build_message(user, partner, stats)
    <<~MSG.strip
      Welcome What Is — Weekly Check-in

      Your week with #{partner.name}:
      • Team response rate: #{stats[:team_response_rate]}%
      • Your avg score: #{stats[:avg_score]}
      • Check-ins completed: #{stats[:check_in_count]}

      Keep welcoming what is.
    MSG
  end
end
