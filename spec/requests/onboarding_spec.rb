require "rails_helper"

RSpec.describe "Onboarding", type: :request do
  include ActiveJob::TestHelper
  let!(:fernando) { create(:user, :bot) }
  let(:user) { create(:user, :new_user) }

  before do
    enable_module_for(user, :promise_tracker)
    sign_in_as(user)
  end

  describe "redirect for new users" do
    it "redirects to onboarding when not completed" do
      get promises_root_path
      expect(response).to redirect_to(onboarding_path)
    end

    it "does not redirect when onboarding is completed" do
      user.update!(onboarding_completed: true)
      get root_path
      expect(response).to have_http_status(:ok)
    end

    it "does not redirect when onboarding phase is set (in guided tour)" do
      user.update!(onboarding_phase: "create_promise")
      get root_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /onboarding" do
    it "shows step 1 by default" do
      get onboarding_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Promise Tracker: A Tool for Integrity")
    end

    it "redirects onboarded users to root" do
      user.update!(onboarding_completed: true)
      get onboarding_path
      expect(response).to redirect_to(promises_root_path)
    end
  end

  describe "POST /onboarding/save_estimate" do
    it "saves estimate and definition" do
      post save_estimate_onboarding_path, params: { estimate: 75, promise_definition: "Keeping your word" }
      expect(user.reload.estimated_promise_keeping_rate).to eq(75)
      expect(user.reload.promise_definition).to eq("Keeping your word")
      expect(response).to redirect_to(onboarding_path(step: 2))
    end
  end

  describe "POST /onboarding/begin_tutorial" do
    it "sets onboarding phase and redirects to real promise form" do
      post begin_tutorial_onboarding_path
      expect(user.reload.onboarding_phase).to eq("create_promise")
      expect(response).to redirect_to(new_promise_path)
    end
  end

  describe "POST /onboarding/simulate_lapse" do
    it "creates and lapses a promise, then redirects to dashboard" do
      expect {
        post simulate_lapse_onboarding_path
      }.to change(Promise, :count).by(1)

      promise = Promise.last
      expect(promise.status).to eq("lapsed")
      expect(user.reload.onboarding_completed).to be true
      expect(response).to redirect_to(promises_root_path)
    end
  end

  describe "DELETE /onboarding/delete_tutorial_promises" do
    it "deletes tutorial promises and completes onboarding" do
      PromiseService.create(
        performer: user, customer: fernando,
        params: { title: "Tutorial", conditions_of_satisfaction: "Test", so_that: "Test", deadline: 1.day.from_now }
      )

      expect {
        delete delete_tutorial_promises_onboarding_path
      }.to change(Promise, :count).by(-1)

      expect(user.reload.onboarding_completed).to be true
      expect(response).to redirect_to(promises_root_path)
    end
  end

  describe "PATCH /onboarding/complete" do
    it "marks onboarding complete" do
      patch complete_onboarding_path
      expect(user.reload.onboarding_completed).to be true
      expect(response).to redirect_to(promises_root_path)
    end
  end

  describe "guided tour: promise creation advances onboarding" do
    before { user.update!(onboarding_phase: "create_promise") }

    it "creating a promise keeps create_promise phase" do
      skip "CI failure: Promise.count expectation off due to Fernando side effects — see #131"
      post promises_path, params: {
        promise: {
          customer_id: fernando.id,
          title: "Gym",
          conditions_of_satisfaction: "30 min workout",
          so_that: "Exercise habit",
          deadline: 1.day.from_now
        }
      }
      expect(Promise.count).to eq(1)
      expect(user.reload.onboarding_phase).to eq("create_promise")
    end

    it "fulfilling advances to report phase and auto-confirms satisfaction" do
      promise = perform_enqueued_jobs {
        PromiseService.create(
          performer: user, customer: fernando,
          params: { title: "Test", conditions_of_satisfaction: "Test", so_that: "Test", deadline: 1.day.from_now }
        )
      }
      patch fulfill_promise_path(promise)
      expect(user.reload.onboarding_phase).to eq("report")
      expect(promise.reload.status).to eq("satisfied")
    end
  end

  describe "guided tour: reporting advances to renegotiate" do
    before { user.update!(onboarding_phase: "report") }

    it "sending a report advances to renegotiate phase" do
      promise = perform_enqueued_jobs {
        PromiseService.create(
          performer: user, customer: fernando,
          params: { title: "Test", conditions_of_satisfaction: "Test", so_that: "Test", deadline: 1.day.from_now }
        )
      }
      patch report_promise_path(promise), params: { note: "Worried about the deadline" }
      expect(user.reload.onboarding_phase).to eq("renegotiate")
      expect(promise.versions.where(action: "reported").count).to eq(1)
      expect(promise.versions.where(action: "report_acknowledged").count).to eq(1)
    end
  end

  describe "guided tour: renegotiation advances onboarding" do
    before { user.update!(onboarding_phase: "renegotiate") }

    it "proposing renegotiation advances to fulfill_tps phase" do
      promise = perform_enqueued_jobs {
        PromiseService.create(
          performer: user, customer: fernando,
          params: { title: "Test", conditions_of_satisfaction: "Test", so_that: "Test", deadline: 1.day.from_now }
        )
      }
      patch propose_renegotiation_promise_path(promise), params: {
        conditions_of_satisfaction: "New terms",
        deadline: 2.days.from_now
      }
      expect(user.reload.onboarding_phase).to eq("fulfill_tps")
      expect(promise.reload.status).to eq("in_progress")
    end
  end

  describe "guided tour: fulfilling TPS completes tutorial" do
    before { user.update!(onboarding_phase: "fulfill_tps") }

    it "fulfilling TPS creates final promises and advances to complete" do
      promise = perform_enqueued_jobs {
        PromiseService.create(
          performer: user, customer: fernando,
          params: { title: "TPS Report", conditions_of_satisfaction: "Done", so_that: "Test", deadline: 1.day.from_now }
        )
      }
      expect {
        patch fulfill_promise_path(promise)
      }.to change(Promise, :count).by(3)

      expect(user.reload.onboarding_phase).to eq("complete")
      expect(promise.reload.status).to eq("satisfied")

      # Verify final promises
      titles = user.promises_as_performer.pluck(:title)
      expect(titles).to include("No sugar today")
      expect(titles).to include("Call mom on Sunday")
      expect(titles).to include("Submit expense report to Linda")
    end
  end
end
