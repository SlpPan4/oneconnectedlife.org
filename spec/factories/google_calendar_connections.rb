FactoryBot.define do
  factory :google_calendar_connection do
    user
    refresh_token { "refresh_#{SecureRandom.hex(8)}" }
    access_token { "access_#{SecureRandom.hex(8)}" }
    token_expires_at { 1.hour.from_now }
    google_email { "test@example.com" }
    google_calendar_id { "cal_#{SecureRandom.hex(6)}@group.calendar.google.com" }
    scopes { GoogleCalendarConnection::SCOPE }
    sync_enabled { true }
    sync_status { "active" }

    trait :broken do
      sync_status { "broken" }
      broken_reason { "token revoked" }
    end

    trait :disabled do
      sync_enabled { false }
    end
  end
end
