FactoryBot.define do
  factory :welcome_check_in do
    user
    sent_at { Time.current }
  end
end
