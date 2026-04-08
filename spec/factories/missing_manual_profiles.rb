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
FactoryBot.define do
  factory :missing_manual_profile do
    user
    questions_per_page { 1 }
    manual_title_style { :care_and_feeding_of }
  end
end
