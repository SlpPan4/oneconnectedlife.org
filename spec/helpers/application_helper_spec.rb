require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  describe "#format_datetime" do
    it "displays time in the current timezone" do
      Time.zone = "Amsterdam"
      dt = Time.utc(2026, 3, 26, 12, 0, 0)
      result = helper.format_datetime(dt)
      expect(result).to include("CET").or include("CEST")
      expect(result).to include("1:00 PM") # UTC 12:00 = CET 13:00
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
end
