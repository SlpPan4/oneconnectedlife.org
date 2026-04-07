require "rails_helper"

RSpec.describe ApplicationJob, type: :job do
  describe "#with_user_timezone" do
    let(:job) { described_class.new }
    let(:user) { create(:user, timezone: "Asia/Tokyo") }

    before { Time.zone = "UTC" }
    after  { Time.zone = "UTC" }

    it "switches Time.zone to the user's timezone for the duration of the block" do
      job.with_user_timezone(user) do
        expect(Time.zone.name).to eq("Asia/Tokyo")
      end
    end

    it "restores the previous Time.zone after the block" do
      job.with_user_timezone(user) { }
      expect(Time.zone.name).to eq("UTC")
    end

    it "makes Date.current evaluate in the user's timezone" do
      # 23:30 UTC == 08:30 next day in Tokyo
      travel_to Time.utc(2026, 4, 7, 23, 30) do
        expect(Date.current).to eq(Date.new(2026, 4, 7)) # baseline: UTC
        job.with_user_timezone(user) do
          expect(Date.current).to eq(Date.new(2026, 4, 8)) # Tokyo's "today"
        end
      end
    end

    it "falls back to UTC when the user has a blank timezone" do
      blank_user = double("user", timezone: "")
      job.with_user_timezone(blank_user) do
        expect(Time.zone.name).to eq("UTC")
      end
    end

    it "tolerates a nil user (falls back to UTC)" do
      job.with_user_timezone(nil) do
        expect(Time.zone.name).to eq("UTC")
      end
    end
  end
end
