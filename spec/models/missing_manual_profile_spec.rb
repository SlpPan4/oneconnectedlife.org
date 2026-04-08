# == Schema Information
#
# Table name: missing_manual_profiles
#
#  id                 :integer          not null, primary key
#  manual_title_style :integer          default("care_and_feeding_of"), not null
#  questions_per_page :integer          default(1), not null
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  user_id            :integer          not null
#
# Indexes
#
#  index_missing_manual_profiles_on_user_id  (user_id) UNIQUE
#
# Foreign Keys
#
#  user_id  (user_id => users.id)
#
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
