FactoryBot.define do
  factory :comment do
    association :user
    association :commentable, factory: :reflection
    content { "Beautiful reflection — I see growth here." }
  end
end
