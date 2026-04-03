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

    it "creates a processing update and enqueues job" do
      expect {
        post life_updates_path, params: { life_update: { video_url: "https://www.youtube.com/watch?v=abc123" } }
      }.to change(LifeUpdate, :count).by(1)
        .and have_enqueued_job(ProcessLifeUpdateJob)

      update = LifeUpdate.last
      expect(update.status).to eq("processing")
      expect(update.video_url).to eq("https://www.youtube.com/watch?v=abc123")
      expect(response).to redirect_to(whois_path(handle: "test-u"))
    end
  end

  describe "PATCH /life_updates/:id" do
    before { sign_in_as(user) }

    let!(:life_update) { user.life_updates.create!(video_url: "https://youtube.com/watch?v=x", title: "Old", status: "published", published_at: Time.current) }

    it "updates the life update" do
      patch life_update_path(life_update), params: { life_update: { title: "New Title" } }
      expect(life_update.reload.title).to eq("New Title")
    end
  end
end
