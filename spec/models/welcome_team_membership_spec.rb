# == Schema Information
#
# Table name: welcome_team_memberships
#
#  id              :integer          not null, primary key
#  role            :string           default("member"), not null
#  status          :string           default("active"), not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  user_id         :integer          not null
#  welcome_team_id :integer          not null
#
# Indexes
#
#  index_welcome_team_memberships_on_user_id                      (user_id)
#  index_welcome_team_memberships_on_welcome_team_id              (welcome_team_id)
#  index_welcome_team_memberships_on_welcome_team_id_and_user_id  (welcome_team_id,user_id) UNIQUE
#
# Foreign Keys
#
#  user_id          (user_id => users.id)
#  welcome_team_id  (welcome_team_id => welcome_teams.id)
#
require "rails_helper"

RSpec.describe WelcomeTeamMembership, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:welcome_team) }
    it { is_expected.to belong_to(:user) }
  end

  describe "validations" do
    it { is_expected.to validate_inclusion_of(:role).in_array(%w[member admin]) }
    it { is_expected.to validate_inclusion_of(:status).in_array(%w[active removed]) }

    it "enforces uniqueness of user per team" do
      team = create(:welcome_team)
      user = create(:user)
      create(:welcome_team_membership, welcome_team: team, user: user)

      duplicate = build(:welcome_team_membership, welcome_team: team, user: user)
      expect(duplicate).not_to be_valid
    end
  end

  describe "scopes" do
    it "returns only active memberships" do
      active = create(:welcome_team_membership, status: "active")
      create(:welcome_team_membership, status: "removed")

      expect(WelcomeTeamMembership.active).to eq([ active ])
    end
  end
end
