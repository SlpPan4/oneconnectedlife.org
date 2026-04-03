require "rails_helper"

RSpec.describe "Past action creation", type: :feature do
  let(:user) { create(:user) }

  before do
    user.enable_module!(:action_game)
    # Set user to expert so they can create past actions
    user.action_game_profile!.update!(integrity_level: "expert")
    sign_in(user)
    expect(page).to have_css("nav")
  end

  it "expert clicks + on a past empty slot and creates an action" do
    visit actions_root_path

    # The sidebar should show + on past empty slots for experts
    past_slot_link = find("a[href*='timeslot=']", match: :first)
    expect(past_slot_link).to have_text("+")

    # Click the + link
    past_slot_link.click

    # Should see the past timeslot commit form
    expect(page).to have_text("Adding action for")

    # Fill in the form
    fill_in "aktion[verb_name]", with: "Programming"
    fill_in "aktion[focus]", with: "Writing tests"

    # Check the choice checkbox
    check "aktion[choice_confirmed]"

    # Submit
    click_button "Add"

    # Should redirect back to dashboard
    expect(page).to have_current_path(actions_root_path)

    # The past slot should now show ? (unreviewed) instead of +
    expect(page).to have_text("?")
  end

  it "non-expert users do not see + on past slots" do
    user.action_game_profile!.update!(integrity_level: "practitioner")
    visit actions_root_path

    # Should not have any + links to past timeslots
    expect(page).not_to have_css("a[href*='timeslot=']")
  end
end
