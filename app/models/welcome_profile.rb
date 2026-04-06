# == Schema Information
#
# Table name: welcome_profiles
#
#  id                :integer          not null, primary key
#  active            :boolean          default(TRUE), not null
#  check_ins_per_day :integer          default(3), not null
#  quiet_end         :string           default("08:00")
#  quiet_start       :string           default("22:00")
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  user_id           :integer          not null
#
# Indexes
#
#  index_welcome_profiles_on_user_id  (user_id) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class WelcomeProfile < ApplicationRecord
  belongs_to :user

  validates :check_ins_per_day, inclusion: { in: 1..10 }

  def active?
    active
  end

  def quiet_hours?(time)
    return false if quiet_start.blank? || quiet_end.blank?

    hour_min = time.strftime("%H:%M")
    if quiet_start < quiet_end
      hour_min >= quiet_start && hour_min < quiet_end
    else
      hour_min >= quiet_start || hour_min < quiet_end
    end
  end

  def waking_start_hour
    quiet_end.present? ? quiet_end.split(":").first.to_i : 8
  end

  def waking_end_hour
    quiet_start.present? ? quiet_start.split(":").first.to_i : 22
  end
end
