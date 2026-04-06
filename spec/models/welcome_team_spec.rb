# == Schema Information
#
# Table name: welcome_teams
#
#  id         :integer          not null, primary key
#  max_size   :integer          default(2), not null
#  name       :string           not null
#  status     :string           default("active"), not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
require "rails_helper"

RSpec.describe WelcomeTeam, type: :model do
  describe "associations" do
    it { is_expected.to have_many(:welcome_team_memberships).dependent(:destroy) }
    it { is_expected.to have_many(:members).through(:welcome_team_memberships) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_inclusion_of(:status).in_array(%w[pending active ended]) }
    it { is_expected.to validate_numericality_of(:max_size).is_greater_than_or_equal_to(2) }
  end

  describe "scopes" do
    it "returns only active teams" do
      active = create(:welcome_team, status: "active")
      create(:welcome_team, status: "ended")

      expect(WelcomeTeam.active).to eq([ active ])
    end
  end

  describe "#generate_name" do
    it "generates a hyphenated name from active member first names" do
      team = create(:welcome_team, name: "placeholder")
      alice = create(:user, name: "Alice Smith")
      bob = create(:user, name: "Bob Jones")
      create(:welcome_team_membership, welcome_team: team, user: alice)
      create(:welcome_team_membership, welcome_team: team, user: bob)

      team.generate_name

      expect(team.name).to eq("Alice-Bob")
    end
  end

  describe "#active_members" do
    it "excludes removed members" do
      team = create(:welcome_team)
      active_member = create(:user)
      removed_member = create(:user)
      create(:welcome_team_membership, welcome_team: team, user: active_member, status: "active")
      create(:welcome_team_membership, welcome_team: team, user: removed_member, status: "removed")

      expect(team.active_members).to include(active_member)
      expect(team.active_members).not_to include(removed_member)
    end
  end

  describe "status methods" do
    let(:team) { create(:welcome_team, status: "pending") }

    it "#pending? returns true for pending teams" do
      expect(team).to be_pending
    end

    it "#activate! transitions to active" do
      team.activate!
      expect(team).to be_active
    end

    it "#end_team! transitions to ended" do
      team.end_team!
      expect(team).to be_ended
    end
  end
end
