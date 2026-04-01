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
end
