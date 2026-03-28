# == Schema Information
#
# Table name: customer_relationships
#
#  id                   :integer          not null, primary key
#  initiated_by         :string           not null
#  missed_confirmations :integer          default(0), not null
#  probation_at         :datetime
#  status               :string           default("pending"), not null
#  suspended_at         :datetime
#  created_at           :datetime         not null
#  updated_at           :datetime         not null
#  customer_id          :integer          not null
#  performer_id         :integer          not null
#
# Indexes
#
#  index_customer_relationships_on_customer_id                   (customer_id)
#  index_customer_relationships_on_customer_id_and_performer_id  (customer_id,performer_id) UNIQUE
#  index_customer_relationships_on_performer_id                  (performer_id)
#
# Foreign Keys
#
#  customer_id   (customer_id => users.id)
#  performer_id  (performer_id => users.id)
#
require "rails_helper"

RSpec.describe CustomerRelationship, type: :model do
  describe "validations" do
    let!(:relationship) { create(:customer_relationship) }

    it "requires unique customer-performer pairs" do
      duplicate = build(:customer_relationship, customer: relationship.customer, performer: relationship.performer)
      expect(duplicate).not_to be_valid
    end

    it "validates status inclusion" do
      rel = build(:customer_relationship, status: "invalid")
      expect(rel).not_to be_valid
    end

    it "validates initiated_by inclusion" do
      rel = build(:customer_relationship, initiated_by: "invalid")
      expect(rel).not_to be_valid
    end
  end

  describe "#accept!" do
    it "changes status to active" do
      rel = create(:customer_relationship, :pending)
      rel.accept!
      expect(rel.reload.status).to eq("active")
    end
  end

  describe "#on_probation?" do
    it "returns true when probation_at is set and not suspended" do
      rel = create(:customer_relationship, probation_at: Time.current)
      expect(rel).to be_on_probation
    end

    it "returns false when suspended" do
      rel = create(:customer_relationship, :suspended, probation_at: 1.week.ago)
      expect(rel).not_to be_on_probation
    end
  end
end
