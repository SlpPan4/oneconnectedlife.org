FactoryBot.define do
  factory :welcome_profile do
    user
    check_ins_per_day { 3 }
    quiet_start { "22:00" }
    quiet_end { "08:00" }
    active { true }
  end
end
