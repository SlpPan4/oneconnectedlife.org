FactoryBot.define do
  factory :missing_manual_profile do
    user
    questions_per_page { 1 }
    manual_title_style { :care_and_feeding_of }
  end
end
