require "rails_helper"

RSpec.describe FernandoAutoResponder do
  let(:performer) { create(:user) }
  let(:bot) { create(:user, :bot) }

  describe ".handle" do
    it "auto-accepts offered promises" do
      promise = create(:promise, performer: performer, customer: bot)
      FernandoAutoResponder.handle(promise)
      expect(promise.reload.status).to eq("in_progress")
    end

    it "auto-confirms fulfilled promises" do
      promise = create(:promise, :active, performer: performer, customer: bot)
      promise.fulfill!(actor: performer)
      FernandoAutoResponder.handle(promise)
      expect(promise.reload.status).to eq("satisfied")
    end

    it "does nothing for non-bot customers" do
      promise = create(:promise, performer: performer, customer: create(:user))
      FernandoAutoResponder.handle(promise)
      expect(promise.reload.status).to eq("acceptance_pending")
    end

    it "auto-confirms cancellation" do
      promise = create(:promise, :active, performer: performer, customer: bot)
      promise.propose_cancellation!(actor: performer)
      FernandoAutoResponder.handle(promise)
      expect(promise.reload.status).to eq("cancelled")
    end

    it "auto-confirms renegotiation" do
      promise = create(:promise, :active, performer: performer, customer: bot)
      promise.propose_renegotiation!(actor: performer, new_conditions: "Run 2 miles")
      FernandoAutoResponder.handle(promise)
      expect(promise.reload.status).to eq("in_progress")
      expect(promise.conditions_of_satisfaction).to eq("Run 2 miles")
    end
  end
end
