require "rails_helper"

RSpec.describe PromiseService do
  include ActiveJob::TestHelper

  let(:performer) { create(:user) }
  let(:customer) { create(:user) }
  let(:bot) { create(:user, :bot) }

  describe ".create" do
    it "creates a promise with initial version" do
      promise = PromiseService.create(
        performer: performer,
        customer: customer,
        params: {
          title: "Run 3 miles",
          conditions_of_satisfaction: "Complete 3 miles on outdoor track by 8am",
          so_that: "Build exercise habit",
          deadline: 1.day.from_now
        }
      )

      expect(promise).to be_persisted
      expect(promise.status).to eq("acceptance_pending")
      expect(promise.versions.count).to eq(1)
      expect(promise.versions.first.action).to eq("offered")
    end

    it "auto-accepts when customer is Fernando" do
      promise = nil
      perform_enqueued_jobs do
        promise = PromiseService.create(
          performer: performer,
          customer: bot,
          params: {
            title: "Run 3 miles",
            conditions_of_satisfaction: "Complete 3 miles on outdoor track by 8am",
            so_that: "Build exercise habit",
            deadline: 1.day.from_now
          }
        )
      end

      expect(promise.reload.status).to eq("in_progress")
      expect(promise.versions.count).to eq(2)
    end
  end

  describe ".fulfill with bot customer" do
    it "auto-confirms satisfied" do
      promise = PromiseService.create(
        performer: performer,
        customer: bot,
        params: {
          title: "Run 3 miles",
          conditions_of_satisfaction: "Complete 3 miles on outdoor track by 8am",
          so_that: "Build exercise habit",
          deadline: 1.day.from_now
        }
      )
      # Run the auto-accept job so promise becomes active
      FernandoAutoResponder.handle(promise.reload)
      expect(promise.reload.status).to eq("in_progress")

      PromiseService.fulfill(promise: promise, actor: performer)
      FernandoAutoResponder.handle(promise.reload)
      expect(promise.reload.status).to eq("satisfied")
    end
  end

  describe "authorization" do
    let(:promise) { create(:promise, performer: performer, customer: customer) }

    it "prevents performer from accepting" do
      expect {
        PromiseService.accept(promise: promise, actor: performer)
      }.to raise_error(PromiseService::AuthorizationError)
    end

    it "prevents customer from fulfilling" do
      promise.accept!(actor: customer)
      expect {
        PromiseService.fulfill(promise: promise, actor: customer)
      }.to raise_error(PromiseService::AuthorizationError)
    end
  end
end
