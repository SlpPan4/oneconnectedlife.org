class WelcomeCheckInJob < ApplicationJob
  queue_as :default

  def perform
    eligible_users.find_each do |user|
      with_user_timezone(user) do
        scheduler = WelcomeCheckInScheduler.new(user)
        next unless scheduler.due?

        check_in = user.welcome_check_ins.create!(sent_at: Time.current)

        url = Rails.application.routes.url_helpers.welcome_check_in_url(
          token: check_in.token,
          host: Rails.application.config.action_mailer.default_url_options[:host] || "oneconnectedlife.org"
        )

        SmsDeliveryService.new(
          to: user.phone_number,
          body: "What feeling is there to welcome now?\n\n#{url}",
          channel: :whatsapp
        ).deliver

        Rails.logger.info("[welcome] Sent check-in #{check_in.id} to #{user.email_address}")
      end
    rescue => e
      Rails.logger.error("[welcome] Failed to send check-in to user #{user.id}: #{e.message}")
    end
  end

  private

  def eligible_users
    User.joins(:welcome_profile)
      .where(welcome_profiles: { active: true })
      .where.not(phone_number: [nil, ""])
  end
end
