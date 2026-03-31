require "rails_helper"

RSpec.describe "Google OAuth sign-in", type: :feature do
  before do
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
      provider: "google_oauth2",
      uid: "123456789",
      info: { email: "oauth@example.com", name: "OAuth User" }
    )
  end

  after do
    OmniAuth.config.mock_auth[:google_oauth2] = nil
  end

  it "Google OAuth button on login page bypasses Turbo for cross-origin redirect" do
    visit new_session_path
    form = find("button", text: "Sign in with Google").ancestor("form")
    expect(form["data-turbo"]).to eq("false")
  end

  it "Google OAuth button on registration page bypasses Turbo for cross-origin redirect" do
    visit new_registration_path
    form = find("button", text: "Sign in with Google").ancestor("form")
    expect(form["data-turbo"]).to eq("false")
  end

  it "completes OAuth flow from login page" do
    visit new_session_path
    click_button "Sign in with Google"
    expect(page).to have_current_path(root_path)
    expect(User.find_by(email_address: "oauth@example.com")).to be_present
  end

  it "completes OAuth flow from registration page" do
    visit new_registration_path
    click_button "Sign in with Google"
    expect(page).to have_current_path(root_path)
    expect(User.find_by(email_address: "oauth@example.com")).to be_present
  end
end
