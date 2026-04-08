require "rails_helper"

RSpec.describe "Profiles — Missing Manual section", type: :request do
  let(:owner) { create(:user, handle: "owner-handle", name: "Owner") }

  let!(:public_question)  { create(:missing_manual_question, category: "Communication", text: "How do you prefer to be reached?") }
  let!(:private_question) { create(:missing_manual_question, category: "Care",          text: "How do I know you are not okay?") }

  describe "GET /who-is/:handle" do
    context "when the user has public Missing Manual entries" do
      let!(:public_entry) {
        create(:missing_manual_entry, user: owner, missing_manual_question: public_question,
               answer: "WhatsApp during the day, no calls.", privacy: :public)
      }
      let!(:private_entry) {
        create(:missing_manual_entry, user: owner, missing_manual_question: private_question,
               answer: "Sensitive answer", privacy: :private)
      }

      before { owner.missing_manual_profile! }

      it "renders the public entries grouped by category" do
        get whois_path(handle: "owner-handle")
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("The care and feeding of Owner")
        expect(response.body).to include("Communication")
        expect(response.body).to include("WhatsApp during the day")
      end

      it "does not include private entries" do
        get whois_path(handle: "owner-handle")
        expect(response.body).not_to include("Sensitive answer")
      end

      it "respects manual_title_style" do
        owner.missing_manual_profile.update!(manual_title_style: :missing_manual_to)
        get whois_path(handle: "owner-handle")
        expect(response.body).to include("Missing Manual to Owner")
      end
    end

    context "when the user has no public entries" do
      it "does not render the section" do
        get whois_path(handle: "owner-handle")
        expect(response.body).not_to include("The care and feeding of")
      end
    end
  end
end
