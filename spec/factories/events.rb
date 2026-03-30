# == Schema Information
#
# Table name: events
#
#  id                      :integer          not null, primary key
#  description             :text
#  event_type              :string           default("standalone")
#  hipsy_event_slug        :string
#  image_url               :string
#  location                :string
#  module_key              :string           default("connection_games"), not null
#  status                  :string           default("draft")
#  timezone                :string
#  title                   :string           not null
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  ticket_tailor_series_id :string
#
FactoryBot.define do
  factory :event do
    title { "Connection Games Night" }
    description { "An evening of authentic connection." }
    location { "Amsterdam" }
    event_type { "standalone" }
    status { "published" }
    module_key { "connection_games" }
    timezone { "Europe/Amsterdam" }

    trait :draft do
      status { "draft" }
    end

    trait :cancelled do
      status { "cancelled" }
    end

    trait :recurring do
      event_type { "recurring" }
      title { "Tuesday Zoom Games" }
      location { "Zoom" }
    end

    trait :workshop do
      event_type { "workshop" }
      title { "Amsterdam Weekend Workshop" }
    end

    trait :with_ticket_tailor do
      ticket_tailor_series_id { "es_123456" }
    end

    trait :with_hipsy do
      hipsy_event_slug { "connection-games-amsterdam" }
    end

    trait :with_sessions do
      after(:create) do |event|
        create(:event_session, event: event, starts_at: 3.days.from_now)
        create(:event_session, event: event, starts_at: 10.days.from_now)
      end
    end
  end

  factory :event_session do
    association :event
    starts_at { 3.days.from_now }
    ends_at { 3.days.from_now + 2.hours }
    status { "scheduled" }

    trait :past do
      starts_at { 3.days.ago }
      ends_at { 3.days.ago + 2.hours }
      status { "completed" }
    end

    trait :with_ticket_tailor do
      ticket_tailor_event_id { "ev_789012" }
    end

    trait :with_hipsy do
      hipsy_event_id { "148968" }
    end
  end
end
