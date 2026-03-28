require "rails_helper"

RSpec.describe CustomerAccountabilityService do
  let(:performer) { create(:user) }
  let(:customer) { create(:user) }
  let!(:relationship) { create(:customer_relationship, customer: customer, performer: performer) }

  describe ".record_missed_confirmation" do
    let(:promise) { create(:promise, :fulfilled_pending, performer: performer, customer: customer) }

    it "increments missed_confirmations" do
      CustomerAccountabilityService.record_missed_confirmation(promise)
      expect(relationship.reload.missed_confirmations).to eq(1)
    end

    it "sets probation after 2 missed confirmations" do
      relationship.update!(missed_confirmations: 1)
      CustomerAccountabilityService.record_missed_confirmation(promise)
      expect(relationship.reload.probation_at).to be_present
    end

    it "suspends after 3rd miss within 30 days of probation" do
      relationship.update!(missed_confirmations: 2, probation_at: 1.week.ago)
      CustomerAccountabilityService.record_missed_confirmation(promise)
      expect(relationship.reload.status).to eq("suspended")
      expect(relationship.suspended_at).to be_present
    end

    it "does not suspend if probation was more than 30 days ago" do
      relationship.update!(missed_confirmations: 2, probation_at: 31.days.ago)
      CustomerAccountabilityService.record_missed_confirmation(promise)
      expect(relationship.reload.status).to eq("active")
    end

    it "skips bot customers" do
      bot = create(:user, :bot)
      bot_promise = create(:promise, :fulfilled_pending, performer: performer, customer: bot)
      expect { CustomerAccountabilityService.record_missed_confirmation(bot_promise) }
        .not_to change { CustomerRelationship.find_by(customer: bot, performer: performer)&.missed_confirmations }
    end
  end
end
