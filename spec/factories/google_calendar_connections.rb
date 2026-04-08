# == Schema Information
#
# Table name: google_calendar_connections
#
#  id                 :integer          not null, primary key
#  access_token       :text
#  broken_reason      :text
#  google_email       :string
#  last_synced_at     :datetime
#  refresh_token      :text
#  scopes             :string
#  sync_enabled       :boolean          default(TRUE), not null
#  sync_status        :string           default("active"), not null
#  token_expires_at   :datetime
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  google_calendar_id :string
#  user_id            :integer          not null
#
# Indexes
#
#  index_google_calendar_connections_on_user_id  (user_id) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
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
