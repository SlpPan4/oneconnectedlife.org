# == Schema Information
#
# Table name: videos
#
#  id               :integer          not null, primary key
#  chapters         :text
#  chat_transcript  :text
#  description      :text
#  duration_seconds :integer
#  published_at     :datetime
#  recorded_on      :date
#  status           :string           default("draft")
#  summary          :text
#  title            :string           not null
#  tldr             :string
#  transcript       :text
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  uploader_id      :integer
#  youtube_id       :string           not null
#  zoom_meeting_id  :string
#
# Indexes
#
#  index_videos_on_recorded_on  (recorded_on)
#  index_videos_on_uploader_id  (uploader_id)
#  index_videos_on_youtube_id   (youtube_id) UNIQUE
#
# Foreign Keys
#
#  uploader_id  (uploader_id => users.id)
#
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

    trait :with_transcript do
      transcript { "[0:00] Hello everyone, welcome to the meeting.\n[0:15] Today we'll discuss T-group facilitation.\n[1:30] Let's get started." }
    end
  end
end
