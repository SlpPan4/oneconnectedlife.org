require "rails_helper"

RSpec.describe "EventSessions", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:event) { create(:event) }

  before { sign_in_as(admin) }

  describe "POST /events/:event_id/event_sessions" do
    it "creates a session" do
      expect {
        post event_event_sessions_path(event), params: {
          event_session: {
            starts_at: 3.days.from_now,
            ends_at: 3.days.from_now + 2.hours
          }
        }
      }.to change(EventSession, :count).by(1)

      expect(response).to redirect_to(event_path(event))
    end

    it "re-renders form on validation error" do
      post event_event_sessions_path(event), params: {
        event_session: { starts_at: nil }
      }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /events/:event_id/event_sessions/:id" do
    let(:session) { create(:event_session, event: event) }

    it "updates the session" do
      patch event_event_session_path(event, session), params: {
        event_session: { title: "Week 1: Intro Games" }
      }
      expect(session.reload.title).to eq("Week 1: Intro Games")
      expect(response).to redirect_to(event_path(event))
    end
  end
end
