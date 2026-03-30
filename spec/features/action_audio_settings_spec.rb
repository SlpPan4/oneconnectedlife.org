require "rails_helper"

RSpec.describe "Action audio settings from navbar", type: :feature do
  let(:user) { create(:user) }

  before do
    user.enable_module!(:action_game)
    sign_in(user)
    expect(page).to have_css("nav") # wait for post-login page to load
  end

  it "enables sound from navbar" do
    visit modules_path
    expect(page).to have_text("Modules")

    # Navbar clock is present with muted speaker icon
    within("#navbar-clock") do
      expect(page).to have_css("[data-action-audio-target='mutedIcon']", visible: true)
      expect(page).to have_css("[data-action-audio-target='unmutedIcon']", visible: false)

      # Click the speaker to enable sound
      find("button", match: :first).click

      # Muted icon disappears, unmuted icon appears with phase color
      expect(page).to have_css("[data-action-audio-target='mutedIcon']", visible: false)
      expect(page).to have_css("[data-action-audio-target='unmutedIcon']", visible: true)

      # Frequency selector is not in navbar (only in settings)
      expect(page).not_to have_css("[data-action-audio-target='frequencySelect']")
    end
  end

  it "audio state survives Turbo navigation to action page" do
    visit modules_path

    within("#navbar-clock") do
      find("button", match: :first).click
      expect(page).to have_css("[data-action-audio-target='unmutedIcon']", visible: true)
    end

    # Wait for audio buffers to load
    sleep 1

    # Navigate to the action page via the clock display link (Turbo navigation)
    find("[data-action-clock-target='clockDisplay']").click
    expect(page).to have_current_path(actions_root_path)

    # Audio state should be restored after Turbo navigation
    started = page.evaluate_script(<<~JS)
      (() => {
        const el = document.getElementById('navbar-clock');
        const app = window.Stimulus || document.querySelector('[data-controller]')?.__stimulus_application;
        const ctrl = app?.getControllerForElementAndIdentifier(el, 'action-audio');
        if (!ctrl) return { error: 'no controller' };
        return {
          started: ctrl.startedValue,
          hasContext: !!ctrl.audioContext,
          bufferCount: Object.keys(ctrl.buffers || {}).length
        };
      })()
    JS

    expect(started["started"]).to be true
    expect(started["hasContext"]).to be true
    expect(started["bufferCount"]).to eq(5)
  end

  it "clicking unmuted icon mutes ticking, clicking again unmutes" do
    visit modules_path

    within("#navbar-clock") do
      # Enable sound
      find("button", match: :first).click
      expect(page).to have_css("[data-action-audio-target='unmutedIcon']", visible: true)

      # Click again to mute ticking
      find("button", match: :first).click

      # Unmuted icon hidden, tick-muted icon visible (phase-colored speaker with X)
      expect(page).to have_css("[data-action-audio-target='unmutedIcon']", visible: false)
      expect(page).to have_css("[data-action-audio-target='tickMutedIcon']", visible: true)
    end

    # Verify JS state: tickMuted is true, started is still true
    state = page.evaluate_script(<<~JS)
      (() => {
        const el = document.getElementById('navbar-clock');
        const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
        return { tickMuted: ctrl.tickMutedValue, started: ctrl.startedValue };
      })()
    JS
    expect(state["tickMuted"]).to be true
    expect(state["started"]).to be true

    within("#navbar-clock") do
      # Click again to unmute ticking
      find("button", match: :first).click

      expect(page).to have_css("[data-action-audio-target='unmutedIcon']", visible: true)
      expect(page).to have_css("[data-action-audio-target='tickMutedIcon']", visible: false)
    end

    # Verify tickMuted is false again
    tick_muted = page.evaluate_script(<<~JS)
      (() => {
        const el = document.getElementById('navbar-clock');
        const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
        return ctrl.tickMutedValue;
      })()
    JS
    expect(tick_muted).to be false
  end

  it "unmuted icon color matches the current phase" do
    visit modules_path

    within("#navbar-clock") do
      # Enable sound
      find("button", match: :first).click

      unmuted = find("[data-action-audio-target='unmutedIcon']")

      # The icon should have one of the phase color classes
      phase_colors = %w[text-red-600 text-green-600 text-yellow-500 text-blue-600 text-gray-800]
      expect(phase_colors.any? { |c| unmuted[:class].include?(c) }).to be true
    end
  end
end
