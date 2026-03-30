RSpec.describe "Events", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:user) { create(:user) }

  describe "GET /events" do
    it "shows events for admins" do
      sign_in_as(admin)
      create(:event, title: "Games Night Amsterdam")
      get events_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Games Night Amsterdam")
    end

    it "redirects non-admins" do
      sign_in_as(user)
      get events_path
      expect(response).to redirect_to(root_path)
    end
  end

  describe "GET /events/:id" do
    let(:event) { create(:event, :with_sessions) }

    it "shows event detail for admins" do
      sign_in_as(admin)
      get event_path(event)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(event.title)
    end
  end

  describe "POST /events" do
    before { sign_in_as(admin) }

    it "creates an event" do
      expect {
        post events_path, params: {
          event: {
            title: "Tuesday Zoom Games",
            location: "Zoom",
            event_type: "recurring",
            module_key: "connection_games",
            status: "draft"
          }
        }
      }.to change(Event, :count).by(1)

      event = Event.last
      expect(event.title).to eq("Tuesday Zoom Games")
      expect(event.module_key).to eq("connection_games")
      expect(response).to redirect_to(event_path(event))
    end

    it "re-renders form on validation error" do
      post events_path, params: { event: { title: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /events/:id" do
    let(:event) { create(:event) }

    before { sign_in_as(admin) }

    it "updates the event" do
      patch event_path(event), params: { event: { title: "Updated Title" } }
      expect(event.reload.title).to eq("Updated Title")
      expect(response).to redirect_to(event_path(event))
    end
  end
end
