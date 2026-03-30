require "rails_helper"

RSpec.describe "Action audio settings from navbar", type: :feature do
  let(:user) { create(:user) }

  before do
    user.enable_module!(:action_game)
    sign_in(user)
    expect(page).to have_css("nav")
  end

  it "enables sound from navbar" do
    visit modules_path
    expect(page).to have_text("Modules")

    within("#navbar-clock") do
      # Inactive icon visible before first click
      expect(page).to have_css("[data-action-audio-target='inactiveIcon']", visible: true)
      expect(page).to have_css("[data-action-audio-target='allIcon']", visible: false)

      # Click to enable sound
      find("button", match: :first).click

      # All-sounds icon appears
      expect(page).to have_css("[data-action-audio-target='inactiveIcon']", visible: false)
      expect(page).to have_css("[data-action-audio-target='allIcon']", visible: true)
    end
  end

  it "audio state survives Turbo navigation to action page" do
    visit modules_path

    within("#navbar-clock") do
      find("button", match: :first).click
      expect(page).to have_css("[data-action-audio-target='allIcon']", visible: true)
    end

    sleep 1

    find("[data-action-clock-target='clockDisplay']").click
    expect(page).to have_current_path(actions_root_path)

    started = page.evaluate_script(<<~JS)
      (() => {
        const el = document.getElementById('navbar-clock');
        const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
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

  it "cycles through three sound modes: all → bells → off → all" do
    visit modules_path

    within("#navbar-clock") do
      # Click 1: activate (all sounds)
      find("button", match: :first).click
      expect(page).to have_css("[data-action-audio-target='allIcon']", visible: true)

      # Click 2: bells only (no ticking)
      find("button", match: :first).click
      expect(page).to have_css("[data-action-audio-target='allIcon']", visible: false)
      expect(page).to have_css("[data-action-audio-target='bellsIcon']", visible: true)

      # Click 3: all muted
      find("button", match: :first).click
      expect(page).to have_css("[data-action-audio-target='bellsIcon']", visible: false)
      expect(page).to have_css("[data-action-audio-target='offIcon']", visible: true)

      # Click 4: back to all sounds
      find("button", match: :first).click
      expect(page).to have_css("[data-action-audio-target='offIcon']", visible: false)
      expect(page).to have_css("[data-action-audio-target='allIcon']", visible: true)
    end

    # Verify JS state
    mode = page.evaluate_script(<<~JS)
      (() => {
        const el = document.getElementById('navbar-clock');
        const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
        return ctrl.soundModeValue;
      })()
    JS
    expect(mode).to eq("all")
  end

  it "gear icon opens settings modal and saving updates tick frequency" do
    # Set initial frequency to 1s
    user.reload.action_game_profile!.update!(ticking_frequency: 1)
    visit modules_path

    # Click the gear icon — modal should open
    within("#navbar-clock") do
      find("button[title='Action Game Settings']").click
    end

    # Modal should be visible with the settings form
    expect(page).to have_text("Action Game Settings")
    expect(page).to have_text("Tick frequency")

    # Change tick frequency to 5s and save
    select "Every 5s", from: "action_game_profile[ticking_frequency]"
    click_button "Save"

    # Wait for save
    sleep 0.5

    # Verify DB updated
    expect(user.action_game_profile!.reload.ticking_frequency).to eq(5)

    # Verify the live audio controller picked up the new value
    freq = page.evaluate_script(<<~JS)
      (() => {
        const el = document.getElementById('navbar-clock');
        const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
        return ctrl ? ctrl.tickingFrequencyValue : null;
      })()
    JS
    expect(freq).to eq(5)
  end

  it "volume sliders update audio controller live" do
    user.action_game_profile!.update!(tick_volume: 50)
    visit modules_path

    within("#navbar-clock") do
      find("button[title='Action Game Settings']").click
    end

    expect(page).to have_text("Tick volume")

    # Set tick volume slider to 80 and fire input event
    page.execute_script(<<~JS)
      const slider = document.querySelector("input[name='action_game_profile[tick_volume]']");
      slider.value = 80;
      slider.dispatchEvent(new Event('input', { bubbles: true }));
    JS

    # Verify the audio controller picked up the new value immediately
    vol = page.evaluate_script(<<~JS)
      (() => {
        const el = document.getElementById('navbar-clock');
        const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
        return ctrl ? ctrl.tickVolumeValue : null;
      })()
    JS
    expect(vol).to eq(80)
  end

  it "all-sounds icon color matches the current phase" do
    visit modules_path

    within("#navbar-clock") do
      find("button", match: :first).click

      all_icon = find("[data-action-audio-target='allIcon']")
      phase_colors = %w[text-red-600 text-green-600 text-yellow-500 text-blue-600 text-gray-800]
      expect(phase_colors.any? { |c| all_icon[:class].include?(c) }).to be true
    end
  end
end
