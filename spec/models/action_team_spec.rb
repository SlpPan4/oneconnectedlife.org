require "rails_helper"

RSpec.describe ActionTeam, type: :model do
  describe "validations" do
    subject { build(:action_team) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:color) }
    it { is_expected.to validate_inclusion_of(:color).in_array(ActionTeam::COLORS) }

    it "is unique by name per user" do
      user = create(:user)
      create(:action_team, user: user, name: "OCL")
      duplicate = build(:action_team, user: user, name: "OCL")
      expect(duplicate).not_to be_valid
    end

    it "allows the same name across different users" do
      create(:action_team, name: "OCL")
      other = build(:action_team, name: "OCL")
      expect(other).to be_valid
    end
  end

  describe "#retag_past_aktions!" do
    let(:user) { create(:user) }
    let(:team) { create(:action_team, user: user, name: "OCL") }
    let(:verb) { Verb.create!(name: "Programming", user: user, action_team: team) }
    let(:other_verb) { Verb.create!(name: "Writing", user: user) }

    it "tags the user's past aktions with verbs belonging to this team" do
      a1 = create(:aktion, user: user, timeslot: 1.day.ago.beginning_of_hour, verb: verb)
      a2 = create(:aktion, user: user, timeslot: 2.days.ago.beginning_of_hour, verb: other_verb)
      a1.update_columns(action_team_id: nil) # bypass inference for setup

      count = team.retag_past_aktions!

      expect(count).to eq(1)
      expect(a1.reload.action_team_id).to eq(team.id)
      expect(a2.reload.action_team_id).to be_nil
    end

    it "skips aktions that already have a team unless force: true" do
      other_team = create(:action_team, user: user, name: "Saxion", color: "amber-500")
      a = create(:aktion, user: user, timeslot: 1.day.ago.beginning_of_hour, verb: verb, action_team: other_team)

      expect(team.retag_past_aktions!).to eq(0)
      expect(a.reload.action_team_id).to eq(other_team.id)

      expect(team.retag_past_aktions!(force: true)).to eq(1)
      expect(a.reload.action_team_id).to eq(team.id)
    end
  end
end
