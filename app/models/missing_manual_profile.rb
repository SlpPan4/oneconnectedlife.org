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
