require "rails_helper"

RSpec.describe MissingManualProfile, type: :model do
  describe "validations" do
    it { is_expected.to validate_inclusion_of(:questions_per_page).in_range(1..5) }
  end

  describe "#title_for" do
    let(:user) { build(:user, name: "Sasha") }

    it "renders care_and_feeding_of by default" do
      profile = build(:missing_manual_profile, manual_title_style: :care_and_feeding_of)
      expect(profile.title_for(user)).to eq("The care and feeding of Sasha")
    end

    it "renders missing_manual_to when chosen" do
      profile = build(:missing_manual_profile, manual_title_style: :missing_manual_to)
      expect(profile.title_for(user)).to eq("Missing Manual to Sasha")
    end
  end
end
