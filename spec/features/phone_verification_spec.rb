require "rails_helper"

RSpec.describe "Phone verification", type: :feature do
  let(:user) { create(:user) }

  before do
    user.enable_module!(:welcome)
  end

  it "skips verification if phone already verified" do
    user.update!(phone_number: "+31641522796")
    create(:phone_verification, :verified, user: user, phone_number: "+31641522796")
    sign_in(user)

    visit welcome_root_path
    expect(page).to have_text("Welcome What Is")
  end

  it "redirects to phone verification when not verified" do
    sign_in(user)
    expect(page).to have_css("nav")

    visit welcome_root_path
    expect(page).to have_text("Connect Your WhatsApp")
    expect(page).to have_text("only used for check-ins")
  end
end
