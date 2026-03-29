require "rails_helper"

RSpec.describe "Action clock", type: :feature do
  let(:user) { create(:user) }

  before do
    user.enable_module!(:action_game)
    sign_in(user)
    expect(page).to have_css("nav")
  end

  it "navbar clock switches from COMMIT to FOCUS after creating an aktion" do
    visit actions_root_path

    navbar_phase = find("#navbar-clock [data-action-clock-target='phase']").text

    # Only meaningful during the commit window
    if navbar_phase == "COMMIT"
      find("input[name='aktion[focus]']").fill_in with: "Write regression tests"
      click_button "Commit"

      expect(page).to have_text("Committed")

      within("#navbar-clock") do
        expect(page).to have_css("[data-action-clock-target='phase']", text: "FOCUS")
      end
    end
  end

  context "full action cycle (commit → focus → review → relax)" do
    let!(:aktion) { create(:aktion, user: user, timeslot: Aktion.current_timeslot) }

    # Helper: override the dashboard clock's secondsIn1800 to simulate a specific
    # point in the 30-minute cycle. The clock ticks every second, so after overriding
    # we wait for the next tick to update the UI.
    # Override the dashboard clock's secondsIn1800 to return a fixed value.
    # This is sticky — the setInterval tick will keep calling our override.
    def simulate_elapsed(seconds)
      page.evaluate_script(<<~JS)
        (() => {
          document.querySelectorAll('[data-controller~="action-clock"]').forEach(el => {
            const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-clock');
            if (ctrl) {
              ctrl.secondsIn1800 = () => #{seconds};
              ctrl.tick();
            }
          });
        })()
      JS
      sleep 0.1 # let the DOM update
    end

    it "shows review form at 22:30 and relax form at 25:00" do
      visit actions_root_path

      # Verify the aktion is showing
      expect(page).to have_text(aktion.focus)

      # Review form should be hidden initially (we don't know what phase we're in,
      # but we can force it)
      simulate_elapsed(10 * 60) # 10 minutes in — deep FOCUS
      expect(page).to have_css("[data-action-clock-target='reviewForm']", visible: false)
      expect(page).to have_css("[data-action-clock-target='relaxForm']", visible: false)

      # Jump to 22:30 — review form should appear
      simulate_elapsed(22 * 60 + 30)
      expect(page).to have_css("[data-action-clock-target='reviewForm']", visible: true)
      expect(page).to have_text("Review")
      expect(page).to have_css("[data-action-clock-target='relaxForm']", visible: false)

      # Fill in and submit the review — radio buttons are hidden inputs with
      # visible span siblings, so we click the span containing "4"
      within("[data-action-clock-target='reviewForm']") do
        # Flow score: first set of radio buttons
        flow_labels = all("label", text: /\A4\z/)
        flow_labels[0].click # first "4" is flow

        # Value score: second set
        flow_labels[1].click # second "4" is value

        fill_in "aktion[flow_notes]", with: "Felt focused"
        fill_in "aktion[value_notes]", with: "Got a lot done"
        click_button "Save Review"
      end

      # Wait for form submission to complete (Turbo Frame redirect)
      sleep 1

      # Verify scores persisted
      aktion.reload
      expect(aktion.flow_score).to eq(4)
      expect(aktion.value_score).to eq(4)
      expect(aktion.completed).to be true
    end

    it "shows relax form at 25:00 with break activities" do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      # Jump to relax phase
      simulate_elapsed(25 * 60)
      expect(page).to have_css("[data-action-clock-target='relaxForm']", visible: true)
      expect(page).to have_text("Break time")

      # Check some break activities and submit
      within("[data-action-clock-target='relaxForm']") do
        check "aktion[break_activities][water]"
        check "aktion[break_activities][stretch]"
        fill_in "aktion[break_activities][breaths]", with: "10"
        click_button "Save Break"
      end

      # Wait for form submission to complete
      sleep 1

      # Verify break activities persisted
      aktion.reload
      expect(aktion.break_activities).to include("water" => "true", "stretch" => "true", "breaths" => "10")
    end
  end
end
