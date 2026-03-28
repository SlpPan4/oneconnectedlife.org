require "rails_helper"

RSpec.describe "Promises", type: :request do
  include ActiveJob::TestHelper
  let(:performer) { create(:user) }
  let(:customer) { create(:user) }
  let!(:relationship) { create(:customer_relationship, customer: customer, performer: performer) }

  describe "as performer" do
    before do
      enable_module_for(performer, :promise_tracker)
      sign_in_as(performer)
    end

    describe "GET /promises" do
      it "lists promises" do
        create(:promise, performer: performer, customer: customer)
        get promises_path
        expect(response).to have_http_status(:ok)
      end
    end

    describe "GET /promises/new" do
      it "shows the creation form" do
        get new_promise_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("New Promise")
      end
    end

    describe "POST /promises" do
      it "creates a promise" do
        expect {
          post promises_path, params: {
            promise: {
              customer_id: customer.id,
              title: "Run 3 miles",
              conditions_of_satisfaction: "Complete 3 miles on outdoor track by 8am",
              so_that: "Build exercise habit",
              deadline: 1.day.from_now
            }
          }
        }.to change(Promise, :count).by(1)

        promise = Promise.last
        expect(promise.status).to eq("acceptance_pending")
        expect(response).to redirect_to(promise_path(promise))
      end

      it "rejects invalid promises" do
        post promises_path, params: {
          promise: {
            customer_id: customer.id,
            title: "",
            conditions_of_satisfaction: "",
            so_that: "",
            deadline: 1.day.from_now
          }
        }
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    describe "PATCH /promises/:id/fulfill" do
      let(:promise) { create(:promise, :active, performer: performer, customer: customer) }

      it "marks promise as fulfilled" do
        patch fulfill_promise_path(promise)
        expect(promise.reload.status).to eq("fulfilled_pending")
      end
    end
  end

  describe "as customer" do
    before do
      enable_module_for(customer, :promise_tracker)
      sign_in_as(customer)
    end

    describe "PATCH /promises/:id/accept" do
      let(:promise) { create(:promise, performer: performer, customer: customer) }

      it "accepts the promise" do
        patch accept_promise_path(promise)
        expect(promise.reload.status).to eq("in_progress")
      end
    end

    describe "PATCH /promises/:id/decline" do
      let(:promise) { create(:promise, performer: performer, customer: customer) }

      it "declines the promise" do
        patch decline_promise_path(promise), params: { note: "Too ambitious" }
        expect(promise.reload.status).to eq("declined")
      end
    end

    describe "PATCH /promises/:id/confirm" do
      let(:promise) { create(:promise, :fulfilled_pending, performer: performer, customer: customer) }

      it "confirms satisfied" do
        patch confirm_promise_path(promise), params: { satisfied: "true" }
        expect(promise.reload.status).to eq("satisfied")
      end

      it "confirms not satisfied" do
        patch confirm_promise_path(promise), params: { satisfied: "false", note: "Not quite" }
        expect(promise.reload.status).to eq("in_progress")
      end
    end
  end

  describe "full lifecycle with Fernando" do
    let(:bot) { create(:user, :bot) }
    let!(:bot_relationship) { create(:customer_relationship, customer: bot, performer: performer) }

    before do
      enable_module_for(performer, :promise_tracker)
      sign_in_as(performer)
    end

    it "auto-accepts and auto-confirms" do
      perform_enqueued_jobs do
        post promises_path, params: {
          promise: {
            customer_id: bot.id,
            title: "Meditate",
            conditions_of_satisfaction: "Meditate for 15 min before 8am",
            so_that: "Start day grounded",
            deadline: 1.day.from_now
          }
        }
      end

      promise = Promise.last
      expect(promise.status).to eq("in_progress") # auto-accepted

      perform_enqueued_jobs { patch fulfill_promise_path(promise) }
      expect(promise.reload.status).to eq("satisfied") # auto-confirmed
    end
  end
end
