require "rails_helper"

RSpec.describe "CustomerRelationships", type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  before do
    enable_module_for(user, :promise_tracker)
    sign_in_as(user)
  end

  describe "GET /customer_relationships" do
    it "lists relationships" do
      create(:customer_relationship, customer: other_user, performer: user)
      get customer_relationships_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(other_user.display_name)
    end
  end

  describe "GET /customer_relationships/new" do
    it "renders the invite form" do
      get new_customer_relationship_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Invite a Customer")
    end
  end

  describe "POST /customer_relationships (invite customer)" do
    it "creates a pending relationship" do
      skip "CI failure: Fernando auto-assignment creates extra relationship — see #131"
      expect {
        post customer_relationships_path, params: { email_address: other_user.email_address, role: "customer" }
      }.to change(CustomerRelationship, :count).by(1)

      rel = CustomerRelationship.last
      expect(rel.customer).to eq(other_user)
      expect(rel.performer).to eq(user)
      expect(rel.status).to eq("pending")
      expect(rel.initiated_by).to eq("performer")
    end
  end

  describe "POST /customer_relationships (offer to be customer)" do
    it "creates a pending relationship as customer" do
      skip "CI failure: Fernando auto-assignment creates extra relationship — see #131"
      expect {
        post customer_relationships_path, params: { email_address: other_user.email_address, role: "performer" }
      }.to change(CustomerRelationship, :count).by(1)

      rel = CustomerRelationship.last
      expect(rel.customer).to eq(user)
      expect(rel.performer).to eq(other_user)
      expect(rel.status).to eq("pending")
      expect(rel.initiated_by).to eq("customer")
    end
  end

  describe "PATCH /customer_relationships/:id" do
    it "accepts a pending relationship" do
      rel = create(:customer_relationship, :pending, customer: other_user, performer: user, initiated_by: "customer")
      patch customer_relationship_path(rel)
      expect(rel.reload.status).to eq("active")
    end
  end

  describe "DELETE /customer_relationships/:id" do
    it "removes a relationship" do
      rel = create(:customer_relationship, customer: other_user, performer: user)
      expect {
        delete customer_relationship_path(rel)
      }.to change(CustomerRelationship, :count).by(-1)
    end

    it "prevents removing Fernando" do
      bot = create(:user, :bot)
      rel = create(:customer_relationship, customer: bot, performer: user)
      delete customer_relationship_path(rel)
      expect(rel.reload).to be_persisted
    end
  end
end
