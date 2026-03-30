# == Schema Information
#
# Table name: reflections
#
#  id               :integer          not null, primary key
#  author_type      :string           default("participant"), not null
#  content          :text             not null
#  submitted_at     :datetime
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  event_session_id :integer
#  participant_id   :integer          not null
#
# Indexes
#
#  index_reflections_on_event_session_id  (event_session_id)
#  index_reflections_on_participant_id    (participant_id)
#
# Foreign Keys
#
#  event_session_id  (event_session_id => event_sessions.id)
#  participant_id    (participant_id => participants.id)
#
FactoryBot.define do
  factory :reflection do
    association :participant
    content { "This session helped me see how I hold back in group settings." }
    author_type { "participant" }

    trait :by_coach do
      author_type { "coach" }
      content { "I noticed real growth in your willingness to be vulnerable." }
    end

    trait :with_event_session do
      association :event_session
    end
  end
end
