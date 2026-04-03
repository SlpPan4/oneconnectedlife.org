# == Schema Information
#
# Table name: friends_reflections
#
#  id          :integer          not null, primary key
#  content     :text             not null
#  week_number :integer
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  user_id     :integer          not null
#
# Indexes
#
#  index_friends_reflections_on_user_id  (user_id)
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
FactoryBot.define do
  factory :friends_reflection do
    user
    content { "Feeling grateful for my circle today." }
    week_number { 1 }
  end
end
