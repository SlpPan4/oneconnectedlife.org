require "rails_helper"

RSpec.describe WelcomeProfile, type: :model do
  it { is_expected.to belong_to(:user) }
  it { is_expected.to validate_inclusion_of(:check_ins_per_day).in_range(1..10) }

  describe "#quiet_hours?" do
    let(:profile) { build(:welcome_profile, quiet_start: "22:00", quiet_end: "08:00") }

    it "returns true during quiet hours (overnight)" do
      expect(profile.quiet_hours?(Time.zone.parse("23:30"))).to be true
      expect(profile.quiet_hours?(Time.zone.parse("03:00"))).to be true
    end

    it "returns false during waking hours" do
      expect(profile.quiet_hours?(Time.zone.parse("12:00"))).to be false
      expect(profile.quiet_hours?(Time.zone.parse("21:00"))).to be false
    end
  end
end
