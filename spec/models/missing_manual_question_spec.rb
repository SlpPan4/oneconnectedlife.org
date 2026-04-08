# == Schema Information
#
# Table name: missing_manual_questions
#
#  id                 :integer          not null, primary key
#  category           :string           not null
#  default_contexts   :json
#  default_importance :integer          default("clear_yes"), not null
#  position           :integer          default(0), not null
#  text               :text             not null
#  visibility         :integer          default("seeded"), not null
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  creator_id         :integer
#
# Indexes
#
#  index_missing_manual_questions_on_category_and_position  (category,position)
#  index_missing_manual_questions_on_creator_id             (creator_id)
#  index_missing_manual_questions_on_visibility             (visibility)
#
# Foreign Keys
#
#  creator_id  (creator_id => users.id)
#
require "rails_helper"

RSpec.describe MissingManualQuestion, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:category) }
    it { is_expected.to validate_presence_of(:text) }
  end

  describe "enums" do
    it "uses the Hell Yes Scale for default_importance" do
      q = build(:missing_manual_question, default_importance: :hell_yes)
      expect(q.default_importance).to eq("hell_yes")
    end

    it "supports visibility states" do
      %i[seeded private pending public].each do |v|
        expect(build(:missing_manual_question, visibility: v)).to be_valid
      end
    end
  end

  describe ".ordered" do
    it "orders by category then position" do
      a = create(:missing_manual_question, category: "Care", position: 2)
      b = create(:missing_manual_question, category: "Care", position: 1)
      c = create(:missing_manual_question, category: "Aaa", position: 5)

      expect(described_class.ordered).to eq([c, b, a])
    end
  end

  describe ".available_to" do
    let(:user)        { create(:user) }
    let(:other)       { create(:user) }
    let!(:seeded)     { create(:missing_manual_question, visibility: :seeded) }
    let!(:public_q)   { create(:missing_manual_question, visibility: :public) }
    let!(:my_private) { create(:missing_manual_question, visibility: :private, creator: user) }
    let!(:my_pending) { create(:missing_manual_question, visibility: :pending, creator: user) }
    let!(:other_priv) { create(:missing_manual_question, visibility: :private, creator: other) }

    it "returns seeded + public + the user's own private and pending" do
      result = described_class.available_to(user)
      expect(result).to include(seeded, public_q, my_private, my_pending)
      expect(result).not_to include(other_priv)
    end

    it "returns only seeded + public when given nil" do
      result = described_class.available_to(nil)
      expect(result).to contain_exactly(seeded, public_q)
    end
  end
end
