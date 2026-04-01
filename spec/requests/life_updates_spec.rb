require "rails_helper"

RSpec.describe "Life Updates", type: :request do
  let(:user) { create(:user, handle: "test-u") }

  describe "GET /life_updates/new" do
    it "requires authentication" do
      get new_life_update_path
      expect(response).to redirect_to(new_session_path)
    end

    context "when authenticated" do
      before { sign_in_as(user) }

      it "renders the form" do
        get new_life_update_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("New Life Update")
      end
    end
  end

  describe "POST /life_updates" do
    before { sign_in_as(user) }

    it "creates a draft update" do
      expect {
        post life_updates_path, params: { life_update: { title: "Summer 2026", body: "Good times." } }
      }.to change(LifeUpdate, :count).by(1)

      update = LifeUpdate.last
      expect(update.title).to eq("Summer 2026")
      expect(update.published_at).to be_nil
    end

    it "creates and publishes an update" do
      post life_updates_path, params: { life_update: { title: "Summer 2026", body: "Good times." }, publish: "1" }

      update = LifeUpdate.last
      expect(update.published_at).to be_present
    end

    it "embeds YouTube videos" do
      post life_updates_path, params: {
        life_update: { title: "Video update", video_url: "https://www.youtube.com/watch?v=abc123" },
        publish: "1"
      }

      update = LifeUpdate.last
      expect(update.youtube_video_id).to eq("abc123")
    end
  end

  describe "PATCH /life_updates/:id" do
    before { sign_in_as(user) }
    let!(:life_update) { user.life_updates.create!(title: "Draft", body: "WIP") }

    it "updates the life update" do
      patch life_update_path(life_update), params: { life_update: { title: "Final" } }
      expect(life_update.reload.title).to eq("Final")
    end

    it "publishes on update" do
      patch life_update_path(life_update), params: { life_update: { title: "Final" }, publish: "1" }
      expect(life_update.reload.published_at).to be_present
    end
  end
end
