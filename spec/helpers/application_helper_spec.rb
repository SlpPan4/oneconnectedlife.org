require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  describe "#format_datetime" do
    it "displays time in the current timezone" do
      Time.zone = "Amsterdam"
      dt = Time.utc(2026, 3, 26, 12, 0, 0)
      result = helper.format_datetime(dt)
      expect(result).to include("CET").or include("CEST")
      # No Current.user → defaults to 24h. UTC 12:00 = CET 13:00 / CEST 14:00.
      expect(result).to match(/1[34]:00/)
    end

    it "uses 12h format when the user prefers 12h" do
      user = create(:user, time_format: "12h")
      allow(Current).to receive(:user).and_return(user)
      Time.zone = "Eastern Time (US & Canada)"
      dt = Time.utc(2026, 3, 26, 17, 0, 0) # 1:00 PM EDT
      result = helper.format_datetime(dt)
      expect(result).to include("1:00 PM")
    end

    it "uses 24h format when the user prefers 24h" do
      user = create(:user, time_format: "24h")
      allow(Current).to receive(:user).and_return(user)
      Time.zone = "Amsterdam"
      dt = Time.utc(2026, 3, 26, 12, 0, 0)
      result = helper.format_datetime(dt)
      expect(result).to match(/1[34]:00/)
      expect(result).not_to include("PM")
    end

    it "returns nil for nil input" do
      expect(helper.format_datetime(nil)).to be_nil
    end
  end

  describe "#format_datetime_long" do
    it "includes timezone abbreviation" do
      Time.zone = "Eastern Time (US & Canada)"
      dt = Time.utc(2026, 3, 26, 12, 0, 0)
      result = helper.format_datetime_long(dt)
      expect(result).to include("EDT").or include("EST")
    end
  end

  describe "#user_time" do
    it "returns 12h format for 12h users" do
      allow(Current).to receive(:user).and_return(create(:user, time_format: "12h", timezone: "UTC"))
      Time.zone = "UTC"
      expect(helper.user_time(Time.utc(2026, 3, 26, 13, 30))).to eq("1:30 PM")
    end

    it "returns 24h format for 24h users" do
      allow(Current).to receive(:user).and_return(create(:user, time_format: "24h", timezone: "UTC"))
      Time.zone = "UTC"
      expect(helper.user_time(Time.utc(2026, 3, 26, 13, 30))).to eq("13:30")
    end

    it "prepends date when with_date: true" do
      allow(Current).to receive(:user).and_return(create(:user, time_format: "24h", timezone: "UTC"))
      Time.zone = "UTC"
      expect(helper.user_time(Time.utc(2026, 3, 26, 13, 30), with_date: true)).to eq("Mar 26, 13:30")
    end

    it "returns nil for nil input" do
      expect(helper.user_time(nil)).to be_nil
    end
  end
end
