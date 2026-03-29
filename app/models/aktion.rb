# == Schema Information
#
# Table name: aktions
#
#  id               :integer          not null, primary key
#  break_activities :json
#  choice_confirmed :boolean          default(FALSE), not null
#  completed        :boolean          default(FALSE), not null
#  focus            :string
#  review_notes     :text
#  timeslot         :datetime         not null
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  user_id          :integer          not null
#
# Indexes
#
#  index_aktions_on_user_id               (user_id)
#  index_aktions_on_user_id_and_timeslot  (user_id,timeslot) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class Aktion < ApplicationRecord
  belongs_to :user

  validates :timeslot, presence: true, uniqueness: { scope: :user_id }

  scope :by_timeslot, -> { order(timeslot: :desc) }
  scope :today, -> { where(timeslot: Time.current.beginning_of_day..Time.current.end_of_day) }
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
