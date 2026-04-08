require "rails_helper"

RSpec.describe "Manual", type: :request do
  let(:user) { create(:user) }

  before { sign_in_as(user) }

  describe "GET /manual" do
    it "lazy-creates a profile + module registration on first visit" do
      expect {
        get manual_root_path
      }.to change { user.reload.module_enabled?(:missing_manual) }.from(false).to(true)

      expect(user.reload.missing_manual_profile).to be_present
      expect(response).to have_http_status(:ok)
    end

    it "shows the empty state when the user has no entries" do
      get manual_root_path
      expect(response.body).to include("Your manual is blank")
    end

    it "shows the user's title via the chosen title style" do
      user.update!(name: "Sasha")
      get manual_root_path
      expect(response.body).to include("The care and feeding of Sasha")
    end

    it "renders answered entries grouped by category" do
      q = create(:missing_manual_question, category: "Communication", text: "How do I do feedback?")
      create(:missing_manual_entry, user: user, missing_manual_question: q, answer: "Direct, with care.", importance: :hell_yes)

      get manual_root_path
      expect(response.body).to include("Communication")
      expect(response.body).to include("How do I do feedback?")
      expect(response.body).to include("Direct, with care.")
      expect(response.body).to include("Hell Yes")
    end
  end
end
