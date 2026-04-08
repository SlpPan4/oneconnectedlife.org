# == Schema Information
#
# Table name: aktions
#
#  id               :integer          not null, primary key
#  break_activities :json
#  choice_confirmed :boolean          default(FALSE), not null
#  completed        :boolean          default(FALSE), not null
#  flow_notes       :text
#  flow_score       :integer
#  focus            :string
#  timeslot         :datetime         not null
#  value_notes      :text
#  value_score      :integer
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  action_team_id   :integer
#  google_event_id  :string
#  user_id          :integer          not null
#  verb_id          :integer
#
# Indexes
#
#  index_aktions_on_action_team_id        (action_team_id)
#  index_aktions_on_user_id               (user_id)
#  index_aktions_on_user_id_and_timeslot  (user_id,timeslot) UNIQUE
#  index_aktions_on_verb_id               (verb_id)
#
# Foreign Keys
#
#  action_team_id  (action_team_id => action_teams.id)
#  user_id         (user_id => users.id)
#  verb_id         (verb_id => verbs.id)
#
FactoryBot.define do
  factory :aktion do
    user
    timeslot { Aktion.current_timeslot }
    focus { "Deep work on OCL" }
    choice_confirmed { true }
    completed { false }
  end
end
