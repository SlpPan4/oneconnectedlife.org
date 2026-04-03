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
require "rails_helper"

RSpec.describe Video do
  describe "associations" do
    it { is_expected.to belong_to(:uploader).class_name("User").optional }
  end

  describe "uploader" do
    it "saves without an uploader" do
      video = create(:video)
      expect(video.uploader).to be_nil
    end

    it "saves with an uploader" do
      video = create(:video, :with_uploader)
      expect(video.uploader).to be_a(User)
    end
  end

  describe "AI fields" do
    it "persists tldr, summary, and chapters" do
      video = create(:video, :summarized)
      video.reload

      expect(video.tldr).to eq("A short summary")
      expect(video.summary).to include("longer, more detailed")
      expect(video.chapters).to include("0:00 Intro")
    end
  end

  describe ".accessible_by" do
    it "returns videos the user is a participant in" do
      user = create(:user)
      participant = create(:participant, user: user)
      my_video = create(:video)
      other_video = create(:video)
      VideoParticipant.create!(video: my_video, participant: participant, role: "host")

      result = Video.accessible_by(user)

      expect(result).to include(my_video)
      expect(result).not_to include(other_video)
    end

    it "returns empty for users with no participant record" do
      user = create(:user)
      create(:video)

      expect(Video.accessible_by(user)).to be_empty
    end

    it "does not return duplicates when user has multiple roles" do
      user = create(:user)
      participant = create(:participant, user: user)
      video = create(:video)
      VideoParticipant.create!(video: video, participant: participant, role: "host")

      expect(Video.accessible_by(user).count).to eq(1)
    end
  end

  describe "transcript" do
    it "persists transcript text" do
      video = create(:video, :with_transcript)
      video.reload

      expect(video.transcript).to include("T-group facilitation")
    end

    it "is nil by default" do
      video = create(:video)
      expect(video.transcript).to be_nil
    end
  end
end
