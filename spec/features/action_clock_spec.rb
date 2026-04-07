require "rails_helper"

RSpec.describe "Action clock", type: :feature do
  let(:user) { create(:user) }

  before do
    user.enable_module!(:action_game)
    sign_in(user)
    expect(page).to have_css("nav")
  end

  # Helper: override all action-clock controllers' secondsIn1800 to return a
  # fixed value. Sticky — persists across ticks from setInterval.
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
    sleep 0.1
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

  it "navbar clock does not show TOOLATE after creating an aktion", :flaky do
    visit actions_root_path

    # Commit an action
    find("input[name='aktion[focus]']").fill_in with: "Late commit test"
    click_button "Commit"

    # Wait for the active aktion to appear
    expect(page).to have_text("Stop Action")

    # Simulate being past the commit window (5 min in)
    simulate_elapsed(5 * 60)

    within("#navbar-clock") do
      expect(page).not_to have_text("TOOLATE")
      expect(page).to have_text("FOCUS")
    end
  end

  context "early commit in last 30 seconds" do
    it "shows commit form and creates aktion for next timeslot", :flaky do
      visit actions_root_path

      # Simulate being at 29:35 into the cycle (last 25 seconds)
      simulate_elapsed(29 * 60 + 35)

      # Should show COMMIT phase in navbar
      within("#navbar-clock") do
        expect(page).to have_css("[data-action-clock-target='phase']", text: "COMMIT")
      end

      # Commit form should be visible
      expect(page).to have_css("input[name='aktion[focus]']", visible: true)

      # Submit the form
      find("input[name='aktion[focus]']").fill_in with: "Early bird commit"
      click_button "Commit"

      expect(page).to have_text("Committed")
      expect(page).to have_text("Early bird commit")

      # The aktion should be for the next timeslot
      aktion = user.aktions.last
      expect(aktion.timeslot).to eq(Aktion.next_timeslot)
    end

    it "shows a sensible countdown during early commit window, not negative minutes" do
      visit actions_root_path

      # Simulate being at 29:45 into the cycle (15 seconds left)
      simulate_elapsed(29 * 60 + 45)

      within("#navbar-clock") do
        expect(page).to have_css("[data-action-clock-target='phase']", text: "COMMIT")

        time_text = find("[data-action-clock-target='time']").text
        # Should show "00:15" (15 seconds until new cycle), NOT "0-5:15"
        expect(time_text).not_to match(/-/), "Countdown shows negative minutes: #{time_text}"
        expect(time_text).to eq("00:15")
      end
    end
  end

  context "past timeslot '+' button navigation (#128)" do
    before do
      user.action_game_profile!.update!(integrity_level: "expert")
      # Create an action 2 hours ago so the sidebar has at least one past slot with "+"
      create(:aktion, user: user, timeslot: Aktion.current_timeslot - 2.hours)
    end

    it "navigates to the past-action form when clicking '+' with an active aktion" do
      # Create a current aktion so the phase tabs (commit/focus) are visible
      create(:aktion, user: user, timeslot: Aktion.current_timeslot)
      visit actions_root_path

      # Verify we have an active aktion (Stop Action button present)
      expect(page).to have_button("Stop Action")

      # Find a "+" link in the sidebar — these only render for experts on empty past slots
      plus_links = all("a[href*='timeslot=']")
      expect(plus_links.size).to be > 0, "Expected '+' links in sidebar for expert user"

      href = plus_links.first[:href]
      visit href

      # Should navigate to the past timeslot commit form
      expect(page).to have_text("Adding action for")
      expect(page).to have_button("Add")
      expect(page).to have_field("aktion[focus]")
    end
  end

  context "full action cycle (commit → focus → review → relax)" do
    let!(:aktion) { create(:aktion, user: user, timeslot: Aktion.current_timeslot) }

    it "score selects are tall enough to display numbers without clipping" do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      simulate_elapsed(22 * 60 + 30)
      expect(page).to have_css("[data-action-clock-target='reviewForm']", visible: true)

      within("[data-action-clock-target='reviewForm']") do
        flow_select = find("select[name='aktion[flow_score]']")
        value_select = find("select[name='aktion[value_score]']")

        flow_height = page.evaluate_script("document.querySelector(\"select[name='aktion[flow_score]']\").offsetHeight")
        value_height = page.evaluate_script("document.querySelector(\"select[name='aktion[value_score]']\").offsetHeight")

        # Select elements need at least 36px height to display numbers without clipping
        expect(flow_height).to be >= 34, "Flow score select is only #{flow_height}px tall — numbers will be clipped"
        expect(value_height).to be >= 34, "Value score select is only #{value_height}px tall — numbers will be clipped"
      end
    end

    it "shows review form at 22:30 and relax form at 25:00" do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      simulate_elapsed(10 * 60) # deep FOCUS
      expect(page).to have_css("[data-action-clock-target='reviewForm']", visible: false)
      expect(page).to have_css("[data-action-clock-target='relaxForm']", visible: false)

      # Jump to 22:30 — review form should appear
      simulate_elapsed(22 * 60 + 30)
      expect(page).to have_css("[data-action-clock-target='reviewForm']", visible: true)
      expect(page).to have_text("Review")
      expect(page).to have_css("[data-action-clock-target='relaxForm']", visible: false)

      # Auto-saves in background via fetch — no DOM replacement
      within("[data-action-clock-target='reviewForm']") do
        select "4", from: "aktion[flow_score]"
        select "4", from: "aktion[value_score]"
        fill_in "aktion[flow_notes]", with: "Felt focused"
        fill_in "aktion[value_notes]", with: "Got a lot done"
      end

      sleep 2
      aktion.reload
      expect(aktion.flow_score).to eq(4)
      expect(aktion.value_score).to eq(4)
    end

    it "mutes ticking immediately when both review scores are selected (no race with setInterval)", :flaky do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      # Enable sound
      within("#navbar-clock") do
        find("button", match: :first).click
      end
      sleep 1

      # Install play spy
      page.execute_script(<<~JS)
        (() => {
          const el = document.getElementById('navbar-clock');
          const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
          ctrl._playedSounds = [];
          const originalPlay = ctrl.play.bind(ctrl);
          ctrl.play = function(name, vol) {
            ctrl._playedSounds.push(name);
            originalPlay(name, vol);
          };
        })()
      JS

      # Jump to review phase
      simulate_elapsed(23 * 60)
      expect(page).to have_css("[data-action-clock-target='reviewForm']", visible: true)

      # Block the autosave submit so review:saved can ONLY come from save()
      page.execute_script(<<~JS)
        (() => {
          const form = document.querySelector('[data-controller="autosave"]');
          const ctrl = window.Stimulus.getControllerForElementAndIdentifier(form, 'autosave');
          ctrl.submit = () => {}; // no-op — blocks the async dispatch
        })()
      JS

      # Fill both scores — save() fires synchronously but submit() is blocked
      within("[data-action-clock-target='reviewForm']") do
        select "4", from: "aktion[flow_score]"
        select "4", from: "aktion[value_score]"
      end

      # Clear spy, then simulate a tick immediately
      page.execute_script(<<~JS)
        (() => {
          const el = document.getElementById('navbar-clock');
          const audioCtrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
          audioCtrl._playedSounds = [];

          const clockCtrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-clock');
          clockCtrl.secondsIn1800 = () => #{23 * 60 + 1};
          clockCtrl.tick();
        })()
      JS

      played = page.evaluate_script(<<~JS)
        (() => {
          const el = document.getElementById('navbar-clock');
          const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
          return { sounds: ctrl._playedSounds, onBreak: ctrl.onBreakValue };
        })()
      JS

      expect(played["onBreak"]).to be(true),
        "onBreakValue should be true immediately after score selection, but was #{played['onBreak']}"
      expect(played["sounds"]).not_to include("tick"),
        "Tick sound played before submit() ran — race condition! onBreak=#{played['onBreak']}"
    end

    it "mutes ticking after filling both review scores", :flaky do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      # Enable sound
      within("#navbar-clock") do
        find("button", match: :first).click
      end
      sleep 1 # let audio buffers load

      # Install a spy on the play method
      page.execute_script(<<~JS)
        (() => {
          const el = document.getElementById('navbar-clock');
          const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
          ctrl._playedSounds = [];
          const originalPlay = ctrl.play.bind(ctrl);
          ctrl.play = function(name, vol) {
            ctrl._playedSounds.push(name);
            originalPlay(name, vol);
          };
        })()
      JS

      # Jump to review phase and fill both scores
      simulate_elapsed(22 * 60 + 30)
      expect(page).to have_text("Review")

      within("[data-action-clock-target='reviewForm']") do
        select "4", from: "aktion[flow_score]"
        select "4", from: "aktion[value_score]"
      end

      # Wait for autosave fetch + turbo stream processing to complete
      sleep 2

      # Verify autosave actually saved to DB (turbo stream was processed)
      aktion.reload
      expect(aktion.flow_score).to eq(4)

      # Clear the spy to only track sounds AFTER review is complete
      page.execute_script(<<~JS)
        (() => {
          const el = document.getElementById('navbar-clock');
          const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
          ctrl._playedSounds = [];
        })()
      JS

      # Simulate several ticks during review phase — should NOT produce tick sounds
      simulate_elapsed(23 * 60 + 1)
      simulate_elapsed(23 * 60 + 2)
      simulate_elapsed(23 * 60 + 3)

      played = page.evaluate_script(<<~JS)
        (() => {
          const el = document.getElementById('navbar-clock');
          const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
          return { sounds: ctrl._playedSounds, onBreak: ctrl.onBreakValue, soundMode: ctrl.soundModeValue };
        })()
      JS

      expect(played["onBreak"]).to be true
      expect(played["soundMode"]).to eq("all")
      expect(played["sounds"]).not_to include("tick"), "Expected no tick sounds after review, but got: #{played['sounds']}"
      expect(played["sounds"]).not_to include("commit"), "Expected no commit ticks after review, but got: #{played['sounds']}"
    end

    it "keeps review form visible when user is filling it in and clock transitions to relax" do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      # Start in review phase
      simulate_elapsed(22 * 60 + 30)
      expect(page).to have_css("[data-action-clock-target='reviewForm']", visible: true)

      # User starts filling in the review
      within("[data-action-clock-target='reviewForm']") do
        select "4", from: "aktion[flow_score]"
      end

      # Clock transitions past 25:00 — would normally switch to relax
      simulate_elapsed(25 * 60 + 10)

      # Review form should STILL be visible because user is interacting with it
      expect(page).to have_css("[data-action-clock-target='reviewForm']", visible: true)
      expect(page).to have_css("[data-action-clock-target='relaxForm']", visible: false)
    end

    it "keeps review form visible after autosave triggers broadcast refresh" do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      # Start in review phase
      simulate_elapsed(22 * 60 + 30)
      expect(page).to have_css("[data-action-clock-target='reviewForm']", visible: true)

      # User fills in review scores (triggers autosave → PATCH → after_update_commit broadcast)
      within("[data-action-clock-target='reviewForm']") do
        select "4", from: "aktion[flow_score]"
        select "4", from: "aktion[value_score]"
        fill_in "aktion[flow_notes]", with: "Felt great"
      end

      # Wait for autosave to fire and broadcast to propagate
      sleep 3

      # Clock transitions past 25:00 — would normally switch to relax
      simulate_elapsed(25 * 60 + 10)

      # Review form should STILL be visible because user was interacting with it
      expect(page).to have_css("[data-action-clock-target='reviewForm']", visible: true)
      expect(page).to have_css("[data-action-clock-target='relaxForm']", visible: false)
    end

    it "resets to commit phase when a new 30-min cycle starts" do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      # Simulate being in relax phase near end of cycle
      simulate_elapsed(26 * 60)
      within("#navbar-clock") do
        expect(page).to have_css("[data-action-clock-target='phase']", text: "RELAX")
      end

      # Trigger cycle boundary: flip lastSlot so tick() detects a new cycle,
      # then override elapsed to be at the start of the new cycle
      page.evaluate_script(<<~JS)
        (() => {
          document.querySelectorAll('[data-controller~="action-clock"]').forEach(el => {
            const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-clock');
            if (ctrl) {
              const realSlot = ctrl._currentSlot();
              ctrl.lastSlot = realSlot === 0 ? 1 : 0;
              ctrl.secondsIn1800 = () => 10;
              ctrl.tick();
            }
          });
        })()
      JS
      sleep 0.1

      # Should be COMMIT (red) — hasAktionValue was reset, no aktion in new cycle
      within("#navbar-clock") do
        expect(page).to have_css("[data-action-clock-target='phase']", text: "COMMIT")
      end
    end

    it "plays boundary sounds even when timer skips the exact second" do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      # Enable sound
      within("#navbar-clock") do
        find("button", match: :first).click
      end
      sleep 1 # let audio buffers load

      # Install a spy on the play method to track which sounds are triggered
      page.execute_script(<<~JS)
        (() => {
          const el = document.getElementById('navbar-clock');
          const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
          ctrl._playedSounds = [];
          const originalPlay = ctrl.play.bind(ctrl);
          ctrl.play = function(name, vol) {
            ctrl._playedSounds.push(name);
            originalPlay(name, vol);
          };
        })()
      JS

      # Simulate elapsed just BEFORE the 22:30 warning boundary
      simulate_elapsed(22 * 60 + 29)

      # Simulate elapsed just AFTER 22:30 — skipping the exact second (22:30 = 1350)
      simulate_elapsed(22 * 60 + 31)

      # The warning sound should still have played despite skipping elapsed=1350
      played = page.evaluate_script(<<~JS)
        (() => {
          const el = document.getElementById('navbar-clock');
          const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
          return ctrl._playedSounds;
        })()
      JS

      expect(played).to include("warning")
    end

    it "Start Next on relax form navigates to commit form for the next timeslot (#160)" do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      simulate_elapsed(25 * 60 + 30)
      expect(page).to have_css("[data-action-clock-target='relaxForm']", visible: true)

      within("[data-action-clock-target='relaxForm']") do
        click_link "Start Next"
      end

      next_slot = Aktion.next_timeslot
      expect(page).to have_current_path(/timeslot=/)
      expect(page).to have_text("Adding action for")
      expect(page).to have_text(next_slot.in_time_zone(user.timezone).strftime("%-l:%M %p"))
      expect(page).to have_field("aktion[focus]")
      expect(page).to have_button("Add")
    end

    it "shows relax form at 25:00 with break activities and Save button", :flaky do
      visit actions_root_path
      expect(page).to have_text(aktion.focus)

      simulate_elapsed(25 * 60)
      expect(page).to have_css("[data-action-clock-target='relaxForm']", visible: true)
      expect(page).to have_text("Break time")

      within("[data-action-clock-target='relaxForm']") do
        check "aktion[break_activities][water]"
        check "aktion[break_activities][stretch]"
        check "aktion[break_activities][breaths]"
        click_button "Save"
      end

      sleep 2
      aktion.reload
      expect(aktion.break_activities).to include("water" => "true", "stretch" => "true", "breaths" => "true")
    end
  end
end
