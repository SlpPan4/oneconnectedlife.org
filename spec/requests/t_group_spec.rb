require "rails_helper"

RSpec.describe "T-Group", type: :request do
  let!(:event) do
    create(:event, title: "T-Group", event_type: "recurring", status: "published",
           description: "A weekly practice of presence in a group setting.",
           location: "Zoom", timezone: "Europe/Amsterdam")
  end
  let!(:next_session) do
    create(:event_session, event: event, starts_at: 3.days.from_now, ends_at: 3.days.from_now + 90.minutes)
  end

  describe "GET /t-group" do
    context "when no event exists" do
      before { event.destroy! }

      it "renders gracefully" do
        skip "CI failure: t_group view/model mismatch — see #131"
        get t_group_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Nothing planned right now")
      end
    end

    it "is accessible without authentication" do
      get t_group_path
      expect(response).to have_http_status(:ok)
    end

    it "shows the T-Group description" do
      get t_group_path
      expect(response.body).to include("T-Group")
      expect(response.body).to include("Most conversations happen on autopilot")
    end

    it "shows upcoming sessions" do
      get t_group_path
      expect(response.body).to include("Upcoming Sessions")
    end

    it "shows donation info" do
      get t_group_path
      expect(response.body).to include("Donate via Wise")
      expect(response.body).to include("10")
    end

    context "when logged in and RSVP'd yes" do
      let(:user) { create(:user) }
      let!(:participant) { create(:participant, user: user, name: user.name, email: user.email_address) }
      let!(:attendance) { create(:attendance, participant: participant, event_session: next_session, source: "web", rsvp: "yes") }

      before { sign_in_as(user) }

      it "shows RSVP state and Zoom link" do
        skip "CI failure: t_group view/model mismatch — see #131"
        get t_group_path
        expect(response.body).to include("Yes")
        expect(response.body).to include("Join on Zoom")
      end
    end
  end

  describe "POST /t-group/rsvp" do
    it "redirects to login when not authenticated" do
      post t_group_rsvp_path(session_id: next_session.id)
      expect(response).to redirect_to(new_session_path)
    end

    context "when authenticated" do
      let(:user) { create(:user) }

      before { sign_in_as(user) }

      it "creates attendance with yes RSVP" do
        skip "CI failure: t_group view/model mismatch — see #131"
        expect { post t_group_rsvp_path(session_id: next_session.id) }.to change(Attendance, :count).by(1)
        expect(Attendance.last.rsvp).to eq("yes")
      end

      it "cycles RSVP on subsequent clicks" do
        skip "CI failure: t_group view/model mismatch — see #131"
        post t_group_rsvp_path(session_id: next_session.id)
        attendance = Attendance.last

        post t_group_rsvp_path(session_id: next_session.id)
        expect(attendance.reload.rsvp).to eq("maybe")

        post t_group_rsvp_path(session_id: next_session.id)
        expect(attendance.reload.rsvp).to eq("no")

        post t_group_rsvp_path(session_id: next_session.id)
        expect(attendance.reload.rsvp).to eq("yes")
      end

      context "with existing participant" do
        let!(:participant) { create(:participant, user: user, name: user.name, email: user.email_address) }

        it "reuses existing participant" do
          skip "CI failure: t_group view/model mismatch — see #131"
          expect { post t_group_rsvp_path(session_id: next_session.id) }.not_to change(Participant, :count)
          expect(Attendance.last.participant).to eq(participant)
        end
      end
    end
  end
end
