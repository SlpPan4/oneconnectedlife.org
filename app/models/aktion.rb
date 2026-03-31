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
#  user_id          :integer          not null
#  verb_id          :integer
#
# Indexes
#
#  index_aktions_on_user_id               (user_id)
#  index_aktions_on_user_id_and_timeslot  (user_id,timeslot) UNIQUE
#  index_aktions_on_verb_id               (verb_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#  verb_id  (verb_id => verbs.id)
#
class Aktion < ApplicationRecord
  belongs_to :user
  belongs_to :verb, optional: true

  validates :timeslot, presence: true, uniqueness: { scope: :user_id }
  validates :flow_score, inclusion: { in: 1..6 }, allow_nil: true
  validates :value_score, inclusion: { in: 1..6 }, allow_nil: true

  scope :by_timeslot, -> { order(timeslot: :desc) }
  scope :today, -> { where(timeslot: Time.current.beginning_of_day..Time.current.end_of_day) }
  scope :for_date, ->(date) { where(timeslot: date.beginning_of_day..date.end_of_day) }
  scope :completed, -> { where(completed: true) }

  def self.current_timeslot(t = nil)
    t ||= Time.current
    if t.min < 30
      t.at_beginning_of_hour
    else
      t.at_beginning_of_hour + 30.minutes
    end
  end

  def self.for_current_slot(user)
    find_by(user: user, timeslot: current_timeslot)
  end
end
