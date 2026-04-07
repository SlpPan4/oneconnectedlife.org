class GoogleCalendarConnection < ApplicationRecord
  SCOPE = "https://www.googleapis.com/auth/calendar.app.created".freeze
  CALENDAR_NAME = "OCL Actions".freeze

  SYNC_STATUSES = %w[active broken revoked].freeze

  belongs_to :user

  encrypts :refresh_token
  encrypts :access_token

  validates :user_id, uniqueness: true
  validates :sync_status, inclusion: { in: SYNC_STATUSES }

  scope :active, -> { where(sync_status: "active", sync_enabled: true) }

  def active?
    sync_status == "active" && sync_enabled? && refresh_token.present?
  end

  def mark_broken!(reason)
    update!(sync_status: "broken", broken_reason: reason.to_s.truncate(500))
  end

  def mark_active!
    update!(sync_status: "active", broken_reason: nil)
  end

  def credentials
    Google::Auth::UserRefreshCredentials.new(
      client_id: ENV.fetch("GOOGLE_CLIENT_ID"),
      client_secret: ENV.fetch("GOOGLE_CLIENT_SECRET"),
      refresh_token: refresh_token,
      scope: SCOPE
    )
  end
end
