# == Schema Information
#
# Table name: welcome_profiles
#
#  id                :integer          not null, primary key
#  active            :boolean          default(TRUE), not null
#  check_ins_per_day :integer          default(3), not null
#  quiet_end         :string           default("08:00")
#  quiet_start       :string           default("22:00")
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  user_id           :integer          not null
#
# Indexes
#
#  index_welcome_profiles_on_user_id  (user_id) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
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
