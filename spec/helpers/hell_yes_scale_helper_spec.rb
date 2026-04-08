require "rails_helper"

RSpec.describe HellYesScaleHelper, type: :helper do
  describe "#hell_yes_label" do
    it "returns the label for a value" do
      expect(helper.hell_yes_label(:hell_yes)).to eq("Hell Yes")
    end
  end

  describe "#hell_yes_description" do
    it "returns the description for a value" do
      expect(helper.hell_yes_description(:no)).to be_present
    end
  end

  describe "#hell_yes_options" do
    it "returns option pairs starting with Hell Yes" do
      expect(helper.hell_yes_options.first).to eq(["Hell Yes", "hell_yes"])
    end
  end
end
