FactoryBot.define do
  factory :video do
    sequence(:youtube_id) { |n| "yt_#{n}" }
    title { "Test Video" }

    trait :with_uploader do
      uploader factory: :user
    end

    trait :summarized do
      tldr { "A short summary" }
      summary { "A longer, more detailed summary of the video content." }
      chapters { "0:00 Intro\n5:00 Main topic\n10:00 Conclusion" }
    end
  end
end
