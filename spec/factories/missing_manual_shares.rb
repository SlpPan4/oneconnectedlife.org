FactoryBot.define do
  factory :missing_manual_share do
    owner factory: :user
    recipient factory: :user
    context { "dating" }
  end
end
