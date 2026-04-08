# == Schema Information
#
# Table name: missing_manual_profiles
#
#  id                 :integer          not null, primary key
#  manual_title_style :integer          default("care_and_feeding_of"), not null
#  questions_per_page :integer          default(1), not null
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  user_id            :integer          not null
#
# Indexes
#
#  index_missing_manual_profiles_on_user_id  (user_id) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
class MissingManualProfile < ApplicationRecord
  belongs_to :user

  enum :manual_title_style, { care_and_feeding_of: 0, missing_manual_to: 1 }, prefix: :title

  validates :questions_per_page, inclusion: { in: 1..5 }

  def title_for(user)
    case manual_title_style
    when "care_and_feeding_of" then "The care and feeding of #{user.name}"
    when "missing_manual_to"   then "Missing Manual to #{user.name}"
    end
  end
end
