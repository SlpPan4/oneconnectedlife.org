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
FactoryBot.define do
  factory :welcome_profile do
    user
    check_ins_per_day { 3 }
    quiet_start { "22:00" }
    quiet_end { "08:00" }
    active { true }
  end
end
