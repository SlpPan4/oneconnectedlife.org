require "rails_helper"

RSpec.describe MissingManualEntry, type: :model do
  describe "validations" do
    it "is unique per user/question" do
      user = create(:user)
      question = create(:missing_manual_question)
      create(:missing_manual_entry, user: user, missing_manual_question: question)
      dup = build(:missing_manual_entry, user: user, missing_manual_question: question)
      expect(dup).not_to be_valid
    end
  end

  describe "enums" do
    it "supports Hell Yes Scale importance" do
      entry = build(:missing_manual_entry, importance: :hell_yes)
      expect(entry.importance).to eq("hell_yes")
    end

    it "defaults privacy to private" do
      expect(MissingManualEntry.new.privacy).to eq("private")
    end
  end

  describe ".new_for" do
    it "pre-fills importance and contexts from the question" do
      question = create(:missing_manual_question, default_importance: :hell_yes, default_contexts: ["dating"])
      user = create(:user)
      entry = described_class.new_for(user: user, question: question)
      expect(entry.importance).to eq("hell_yes")
      expect(entry.contexts).to eq(["dating"])
      expect(entry.privacy).to eq("private")
    end
  end

  describe "#in_context?" do
    it "is true when the context is set" do
      entry = build(:missing_manual_entry, contexts: ["dating", "deep_friendship"])
      expect(entry.in_context?(:dating)).to be true
      expect(entry.in_context?(:work)).to be false
    end
  end
end
