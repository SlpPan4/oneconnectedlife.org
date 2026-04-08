require "rails_helper"

RSpec.describe HellYesScale do
  describe "VALUES" do
    it "lists six values from highest to lowest" do
      expect(described_class::VALUES).to eq(
        %i[hell_yes excited_yes clear_yes sure maybe no]
      )
    end
  end

  describe "LABELS" do
    it "has a human label for every value" do
      described_class::VALUES.each do |v|
        expect(described_class::LABELS[v]).to be_present
      end
    end
  end

  describe "DESCRIPTIONS" do
    it "has a description for every value" do
      described_class::VALUES.each do |v|
        expect(described_class::DESCRIPTIONS[v]).to be_present
      end
    end
  end

  describe ".enum_mapping" do
    subject(:mapping) { described_class.enum_mapping }

    it "maps every value to a unique integer" do
      expect(mapping.keys).to match_array(described_class::VALUES.map(&:to_s))
      expect(mapping.values).to match_array((0..5).to_a)
    end

    it "orders values low → high so DESC sorts most-important first" do
      expect(mapping["no"]).to be < mapping["maybe"]
      expect(mapping["maybe"]).to be < mapping["sure"]
      expect(mapping["sure"]).to be < mapping["clear_yes"]
      expect(mapping["clear_yes"]).to be < mapping["excited_yes"]
      expect(mapping["excited_yes"]).to be < mapping["hell_yes"]
    end

    it "uses string keys (Rails enum requirement)" do
      expect(mapping.keys).to all(be_a(String))
    end
  end

  describe ".label_for" do
    it "looks up by symbol" do
      expect(described_class.label_for(:hell_yes)).to eq("Hell Yes")
    end

    it "accepts strings too" do
      expect(described_class.label_for("excited_yes")).to eq("Excited Yes")
    end
  end

  describe ".options_for_select" do
    it "returns [label, value] pairs in highest → lowest order" do
      expect(described_class.options_for_select.first).to eq(["Hell Yes", "hell_yes"])
      expect(described_class.options_for_select.last).to eq(["No", "no"])
    end
  end
end
