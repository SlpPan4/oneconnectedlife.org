require "rails_helper"

RSpec.describe "WelcomeResources", type: :request do
  let(:user) { create(:user) }

  before do
    user.enable_module!(:welcome)
    sign_in_as(user)
  end

  describe "POST /welcome/resources" do
    it "creates a resource" do
      expect {
        post welcome_resources_path,
          params: { welcome_resource: { title: "This too shall pass", kind: "quote", body: "It does." } }
      }.to change { user.welcome_resources.count }.by(1)
    end

    it "rejects invalid kinds" do
      post welcome_resources_path,
        params: { welcome_resource: { title: "Bad", kind: "nonsense" } },
        headers: { "Accept" => "text/vnd.turbo-stream.html" }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /welcome/resources/:id" do
    it "updates the resource" do
      resource = create(:welcome_resource, user: user, title: "Old")
      patch welcome_resource_path(resource),
        params: { welcome_resource: { title: "New", kind: resource.kind } }
      expect(resource.reload.title).to eq("New")
    end
  end

  describe "DELETE /welcome/resources/:id" do
    it "destroys the resource" do
      resource = create(:welcome_resource, user: user)
      expect {
        delete welcome_resource_path(resource)
      }.to change { user.welcome_resources.count }.by(-1)
    end

    it "does not allow destroying another user's resource" do
      other = create(:user)
      resource = create(:welcome_resource, user: other)
      delete welcome_resource_path(resource)
      expect(response).to have_http_status(:not_found)
      expect(WelcomeResource.exists?(resource.id)).to be(true)
    end
  end
end
