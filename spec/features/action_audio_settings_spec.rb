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

  it "gear icon links to action game settings tab" do
    visit modules_path

    within("#navbar-clock") do
      link = find("a[title='Action Game Settings']")
      expect(link[:href]).to include("tab=action_game")
    end
  end

  it "syncs ticking frequency to the running clock after saving settings" do
    profile = user.action_game_profile!
    profile.update!(ticking_frequency: 5)

    visit actions_root_path

    # Confirm the navbar clock loaded with the old value
    freq_before = page.evaluate_script(<<~JS)
      (() => {
        const el = document.getElementById('navbar-clock');
        const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
        return ctrl?.tickingFrequencyValue;
      })()
    JS
    expect(freq_before).to eq(5)

    # Navigate to settings page via Turbo (navbar-clock persists via data-turbo-permanent)
    visit settings_path(tab: "action_game")
    select "Every 1s", from: "Ticking frequency"
    click_button "Save"

    expect(page).to have_content("Action Game settings updated")

    # The audio controller on the permanent navbar-clock should have the new value
    freq_after = page.evaluate_script(<<~JS)
      (() => {
        const el = document.getElementById('navbar-clock');
        const ctrl = window.Stimulus.getControllerForElementAndIdentifier(el, 'action-audio');
        return ctrl?.tickingFrequencyValue;
      })()
    JS
    expect(freq_after).to eq(1)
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
