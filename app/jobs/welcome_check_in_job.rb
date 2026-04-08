class WelcomeCheckInJob < ApplicationJob
  queue_as :default

  def perform
    eligible_users.find_each do |user|
      with_user_timezone(user) do
        scheduler = WelcomeCheckInScheduler.new(user)
        next unless scheduler.due?

        # Build (don't save) so we have a token for the URL.
        # Token is normally set by a before_validation hook, but we want it
        # before saving — generate explicitly.
        check_in = user.welcome_check_ins.build(
          sent_at: Time.current,
          token: SecureRandom.urlsafe_base64(16)
        )

        url = Rails.application.routes.url_helpers.welcome_check_in_url(
          token: check_in.token,
          host: Rails.application.config.action_mailer.default_url_options[:host] || "oneconnectedlife.org"
        )

        # Send first; only persist the check-in if Twilio actually accepted it.
        # Otherwise the dashboard would show a phantom check-in for an SMS
        # that never went out. See #183 for full delivery-status tracking.
        SmsDeliveryService.new(
          to: user.phone_number,
          body: "What feeling is there to welcome now?\n\n#{url}",
          channel: :whatsapp
        ).deliver

        check_in.save!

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
