# == Schema Information
#
# Table name: promises
#
#  id                         :integer          not null, primary key
#  cancel_proposed_by         :integer
#  conditions_of_satisfaction :text             not null
#  confirmation_note          :text
#  deadline                   :datetime         not null
#  deadline_reminded_at       :datetime
#  decline_note               :text
#  fulfillment_note           :text
#  learning                   :text
#  promise_type               :string           default("self"), not null
#  reflection                 :text
#  renegotiation_proposed_by  :integer
#  so_that                    :text             not null
#  status                     :string           default("acceptance_pending"), not null
#  title                      :string           not null
#  version_number             :integer          default(1), not null
#  created_at                 :datetime         not null
#  updated_at                 :datetime         not null
#  customer_id                :integer          not null
#  performer_id               :integer          not null
#
# Indexes
#
#  index_promises_on_customer_id              (customer_id)
#  index_promises_on_customer_id_and_status   (customer_id,status)
#  index_promises_on_performer_id             (performer_id)
#  index_promises_on_performer_id_and_status  (performer_id,status)
#  index_promises_on_status_and_deadline      (status,deadline)
#
# Foreign Keys
#
#  customer_id   (customer_id => users.id)
#  performer_id  (performer_id => users.id)
#
require "rails_helper"

RSpec.describe Promise, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:conditions_of_satisfaction) }
    it { is_expected.to validate_presence_of(:so_that) }
    it { is_expected.to validate_presence_of(:deadline) }

    it "requires deadline to be in the future on create" do
      promise = build(:promise, deadline: 1.hour.ago)
      expect(promise).not_to be_valid
      expect(promise.errors[:deadline]).to include("must be in the future")
    end
  end

  describe "state machine" do
    let(:performer) { create(:user) }
    let(:customer) { create(:user) }
    let(:promise) { create(:promise, performer: performer, customer: customer) }

    describe "#accept!" do
      it "transitions from acceptance_pending to in_progress" do
        promise.accept!(actor: customer)
        expect(promise.reload.status).to eq("in_progress")
      end

      it "creates a version record" do
        promise.accept!(actor: customer)
        version = promise.versions.last
        expect(version.action).to eq("accepted")
        expect(version.actor).to eq(customer)
      end

      it "rejects invalid transitions" do
        promise.accept!(actor: customer)
        expect { promise.accept!(actor: customer) }.to raise_error(PromiseStateMachine::InvalidTransition)
      end
    end

    describe "#decline!" do
      it "transitions from offered to declined with note" do
        promise.decline!(actor: customer, note: "Too ambitious")
        expect(promise.reload.status).to eq("declined")
        expect(promise.decline_note).to eq("Too ambitious")
      end
    end

    describe "#fulfill!" do
      before { promise.accept!(actor: customer) }

      it "transitions from active to fulfilled_pending" do
        promise.fulfill!(actor: performer, note: "Done!")
        expect(promise.reload.status).to eq("fulfilled_pending")
        expect(promise.fulfillment_note).to eq("Done!")
      end
    end

    describe "#confirm_satisfied!" do
      before do
        promise.accept!(actor: customer)
        promise.fulfill!(actor: performer)
      end

      it "transitions to satisfied" do
        promise.confirm_satisfied!(actor: customer, note: "Great job")
        expect(promise.reload.status).to eq("satisfied")
        expect(promise.confirmation_note).to eq("Great job")
      end
    end

    describe "#confirm_not_satisfied!" do
      before do
        promise.accept!(actor: customer)
        promise.fulfill!(actor: performer)
      end

      it "reverts to in_progress" do
        promise.confirm_not_satisfied!(actor: customer, note: "Not quite")
        expect(promise.reload.status).to eq("in_progress")
        expect(promise.fulfillment_note).to be_nil
      end
    end

    describe "renegotiation" do
      before { promise.accept!(actor: customer) }

      it "proposes and confirms renegotiation" do
        promise.propose_renegotiation!(
          actor: performer,
          new_conditions: "Run 2 miles",
          new_deadline: 2.days.from_now
        )
        expect(promise.reload.status).to eq("renegotiating")

        promise.confirm_renegotiation!(actor: customer)
        expect(promise.reload.status).to eq("in_progress")
        expect(promise.conditions_of_satisfaction).to eq("Run 2 miles")
        expect(promise.version_number).to eq(2)
      end
    end

    describe "cancellation" do
      before { promise.accept!(actor: customer) }

      it "proposes and confirms cancellation" do
        promise.propose_cancellation!(actor: performer)
        expect(promise.reload.status).to eq("cancel_proposed")

        promise.confirm_cancellation!(actor: customer)
        expect(promise.reload.status).to eq("cancelled")
      end

      it "can reject cancellation" do
        promise.propose_cancellation!(actor: performer)
        promise.reject_cancellation!(actor: customer)
        expect(promise.reload.status).to eq("in_progress")
      end
    end

    describe "#lapse!" do
      before { promise.accept!(actor: customer) }

      it "transitions to lapsed" do
        promise.lapse!
        expect(promise.reload.status).to eq("lapsed")
      end
    end

    describe "#revoke_satisfaction!" do
      let(:bot_customer) { create(:user, :bot) }
      let(:bot_promise) { create(:promise, performer: performer, customer: bot_customer) }

      before do
        bot_promise.accept!(actor: bot_customer)
        bot_promise.fulfill!(actor: performer, note: "Done")
        bot_promise.confirm_satisfied!(actor: bot_customer, note: "Auto-confirmed")
      end

      it "transitions from satisfied to in_progress for bot-customer promises" do
        bot_promise.revoke_satisfaction!(actor: performer)
        expect(bot_promise.reload.status).to eq("in_progress")
      end

      it "clears fulfillment and confirmation notes" do
        bot_promise.revoke_satisfaction!(actor: performer)
        bot_promise.reload
        expect(bot_promise.fulfillment_note).to be_nil
        expect(bot_promise.confirmation_note).to be_nil
      end

      it "creates a version record" do
        bot_promise.revoke_satisfaction!(actor: performer)
        version = bot_promise.versions.last
        expect(version.action).to eq("satisfaction_revoked")
        expect(version.actor).to eq(performer)
      end

      it "raises for non-bot customer promises" do
        promise.accept!(actor: customer)
        promise.fulfill!(actor: performer)
        promise.confirm_satisfied!(actor: customer)
        expect { promise.revoke_satisfaction!(actor: performer) }.to raise_error(PromiseStateMachine::InvalidTransition)
      end
    end
  end

  describe "#satisfied_outcome?" do
    it "returns true for satisfied" do
      expect(build(:promise, :satisfied)).to be_satisfied_outcome
    end

    it "returns true for cancelled" do
      expect(build(:promise, :cancelled)).to be_satisfied_outcome
    end

    it "returns false for lapsed" do
      expect(build(:promise, :lapsed)).not_to be_satisfied_outcome
    end
  end
end
