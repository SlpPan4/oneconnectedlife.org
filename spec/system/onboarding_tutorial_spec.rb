require "rails_helper"

RSpec.describe "Onboarding tutorial", type: :feature do
  let!(:fernando) { create(:user, :bot) }
  let(:user) { create(:user, :new_user) }

  before do
    user.enable_module!(:promise_tracker)
    sign_in(user)
    expect(page).to have_content("OCL") # wait for sign-in to complete
    visit promises_root_path
  end

  def dismiss_tour
    return unless page.has_css?(".driver-popover", wait: 3)
    page.execute_script <<~JS
      // Remove all driver.js overlays and popovers from the DOM
      document.querySelectorAll('.driver-popover, .driver-overlay').forEach(el => el.remove());
      document.querySelectorAll('.driver-active-element').forEach(el => el.classList.remove('driver-active-element'));
      document.body.classList.remove('driver-active', 'driver-fade', 'driver-simple');
      // Also destroy the Stimulus-managed instance
      const controller = document.querySelector('[data-controller*="onboarding-tour"]');
      if (controller) {
        const stimController = window.Stimulus?.getControllerForElementAndIdentifier?.(controller, 'onboarding-tour');
        if (stimController?.driverInstance) stimController.driverInstance.destroy();
      }
    JS
    expect(page).not_to have_css(".driver-popover", wait: 5)
  end

  it "walks through the full tutorial flow" do
    # Scenario 1: Begin the tutorial
    expect(page).to have_content("Promise Tracker: A Tool for Integrity")
    fill_in "promise_definition", with: "Keeping my word to people I care about"
    fill_in "estimate", with: "80"
    click_button "Next"

    expect(page).to have_content("So, what is a promise?")
    click_button "Let's begin"
    expect(page).to have_current_path(new_promise_path)

    # Scenario 2: Create first promise
    dismiss_tour

    find("span", text: "Myself").click
    select "Fernando Flores (Practice)", from: "promise_customer_id"
    fill_in "Promise", with: "Go to the gym"
    fill_in "Conditions of satisfaction", with: "30-minute workout completed"
    fill_in "So that...", with: "I build a consistent exercise habit"
    find("[data-action='click->deadline-picker#setDeadline'][data-deadline-picker-hours-param='48']").click
    click_button "Make this promise"

    # Should be on the dashboard (practice mode) with Acceptance Pending
    expect(page).to have_current_path(promises_root_path(mode: "practice"))
    expect(page).to have_content("Go to the gym")
    expect(page).to have_content("Acceptance Pending")

    # Scenario 3: Fernando accepts after 15 seconds
    # Dashboard auto-refreshes via Turbo — status changes from Acceptance Pending to In Progress
    dismiss_tour
    expect(page).to have_content("In Progress", wait: 20)
    expect(page).not_to have_content("Acceptance Pending")

    # After refresh, tour shows "Fernando accepted!" — dismiss it
    dismiss_tour if page.has_css?(".driver-popover", wait: 3)

    # Scenario 4: Fulfill first promise
    # Click on the promise on the dashboard to go to the show page
    click_link "Go to the gym"
    expect(page).to have_content("In Progress")
    dismiss_tour

    # Mark Fulfilled — Fernando auto-confirms, redirects to dashboard
    click_button "Mark Fulfilled"
    expect(page).to have_current_path(promises_root_path(mode: "practice"))
    expect(page).to have_content("Finish the TPS report")

    # Dashboard shows TPS promise — click into it
    dismiss_tour
    click_link "Finish the TPS report with the new cover sheet"
    expect(page).to have_content("In Progress")

    # Scenario 5: Report status on TPS promise
    dismiss_tour
    find("summary", text: "Send a status update").click
    fill_in "report-note", with: "I'm worried about the deadline — the cover sheet requirements are unclear"
    click_button "Send"

    # Fernando acknowledges the report, page refreshes with renegotiate tour
    expect(page).to have_content("Status update sent")
    expect(page).to have_content("worried about the deadline")
    expect(page).to have_content("thanks for the heads up")

    # Scenario 6: Renegotiate TPS promise
    dismiss_tour
    click_link "Request Renegotiation"
    expect(page).to have_button("Request Renegotiation")

    # Change both conditions and deadline
    find("textarea[name='conditions_of_satisfaction']").fill_in with: "TPS report completed with updated cover sheet, reviewed by Peter"
    new_deadline = 7.days.from_now
    find("input[name='deadline']").fill_in with: new_deadline.strftime("%Y-%m-%dT%H:%M")
    click_button "Request Renegotiation"

    # Fernando auto-confirms, back on TPS show page with new terms
    expect(page).to have_content("In Progress")
    expect(page).to have_content("reviewed by Peter")

    # Scenario 7: Fulfill TPS promise
    dismiss_tour
    click_button "Mark Fulfilled"
    expect(page).to have_current_path(promises_root_path(mode: "practice"))

    # Scenario 8: Final scorecard
    expect(page).to have_content("Satisfaction Rate")
    expect(page).to have_content("Recovery Rate")
    expect(page).to have_content("80")   # 80% satisfaction (4/5)
    expect(page).to have_content("66.7") # 66.7% recovery (2/3)
  end

  it "can exit the tutorial early" do
    expect(page).to have_content("Promise Tracker: A Tool for Integrity")
    fill_in "promise_definition", with: "Keeping my word"
    fill_in "estimate", with: "80"
    click_button "Next"
    click_button "Let's begin"

    # Now in tutorial — exit via navbar dropdown
    dismiss_tour
    find("details summary").click
    click_button "Exit tutorial"

    # Should be on dashboard, no tour
    expect(page).to have_current_path(promises_root_path)
    expect(page).to have_content("Tutorial skipped. Click your name")
    expect(page).not_to have_css(".driver-popover")
  end

  it "can exit and restart the tutorial" do
    # Complete onboarding via the questionnaire first
    expect(page).to have_content("Promise Tracker: A Tool for Integrity")
    fill_in "promise_definition", with: "Keeping my word"
    fill_in "estimate", with: "80"
    click_button "Next"
    click_button "Let's begin"
    dismiss_tour
    find("details summary").click
    click_button "Exit tutorial"

    # Now go to settings promise tracker tab and restart
    visit settings_path(tab: "promise_tracker")
    page.execute_script("window.confirm = () => true")
    click_button "Restart promises tutorial"

    # Should be on the new promise page with the tour running
    expect(page).to have_current_path(new_promise_path)
    expect(page).to have_css(".driver-popover", wait: 10)
  end
end
