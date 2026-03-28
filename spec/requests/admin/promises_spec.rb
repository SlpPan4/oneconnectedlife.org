require "rails_helper"

RSpec.describe "Admin::Promises", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:promise) { create(:promise) }

  before { sign_in_as(admin) }

  describe "GET /admin/promises" do
    it "lists all promises" do
      promise # create
      get admin_promises_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(promise.title)
    end

    it "filters by status" do
      offered = create(:promise, title: "Offered one")
      active = create(:promise, :active, title: "Active one")
      get admin_promises_path(status: "in_progress")
      expect(response.body).to include("Active one")
      expect(response.body).not_to include("Offered one")
    end
  end

  describe "GET /admin/promises/:id/edit" do
    it "shows edit form" do
      get edit_admin_promise_path(promise)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "PATCH /admin/promises/:id" do
    it "updates the promise" do
      patch admin_promise_path(promise), params: { promise: { title: "Updated title" } }
      expect(promise.reload.title).to eq("Updated title")
      expect(response).to redirect_to(admin_promise_path(promise))
    end
  end
end
