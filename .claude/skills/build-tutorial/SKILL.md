---
name: build-tutorial
description: Build an interactive onboarding tutorial for a Rails app using driver.js guided tours
argument-hint: [description of what the tutorial should teach]
disable-model-invocation: true
effort: max
---

# Build an Interactive Onboarding Tutorial

Build a guided onboarding tutorial for a Rails + Hotwire app using driver.js. Follow the patterns below — they've been validated in production.

## Architecture

### Stack
- **driver.js** for tour overlays (popover steps, element highlighting)
- **Stimulus controller** (`onboarding_tour_controller.js`) manages tour lifecycle
- **User model** tracks progress via `onboarding_phase` (string) and `onboarding_completed` (boolean)
- **Server-side progression** in a controller concern (`OnboardingProgression`)
- Tour steps defined as a JS object keyed by `"phase:controller_action"`

### How it works
1. Layout renders `data-controller="onboarding-tour"` with phase/page values on `<main>`
2. Stimulus controller connects, looks up steps for the current `phase:page` key
3. driver.js renders the tour overlay
4. User actions (form submits, button clicks) trigger server-side phase advancement
5. Redirects land on new pages where the next tour phase fires

## Implementation Checklist

### 1. Tour Controller (Stimulus)
```javascript
import { Controller } from "@hotwired/stimulus"
import { driver } from "driver.js"

export default class extends Controller {
  static values = { phase: String, page: String }

  connect() {
    if (!this.phaseValue) return
    requestAnimationFrame(() => this.startTour())
  }

  // Handle Turbo morph — page value changes without reconnecting
  pageValueChanged() {
    if (!this.phaseValue || !this.isConnected) return
    if (this.driverInstance) {
      this.driverInstance.destroy()
      this.driverInstance = null
    }
    requestAnimationFrame(() => this.startTour())
  }
}
```

### 2. Phase Progression (Rails concern)
- Track phases as strings on the user model: `onboarding_phase`, `onboarding_completed`
- Advance phases in controller actions via `advance_onboarding(resource)`
- Handle redirects via `onboarding_redirect_after_action(resource)`
- Bot/practice users should auto-respond immediately during tutorial (no delays)

### 3. Tour Step Patterns

**Auto-fill fields on step exit** (fill only if user left it empty):
```javascript
{
  element: "#field-title",
  popover: { title: "...", description: "..." },
  onDeselected: () => {
    const el = document.getElementById("my_field")
    if (el && !el.value) el.value = "Example value"
  }
}
```

**Conditional steps** (only show if element exists):
```javascript
...(document.getElementById("some-btn") ? [{
  element: "#some-btn",
  popover: { title: "...", description: "..." }
}] : [])
```

**Dynamic steps** (computed at runtime, not in static object):
```javascript
if (this.tourKey === "phase:page") {
  return this.computeSteps()
}
```

**Programmatic selection** (toggle UI state during tour):
```javascript
onHighlightStarted: () => {
  const radio = document.getElementById("my_radio")
  if (radio) { radio.checked = true; radio.dispatchEvent(new Event("change", { bubbles: true })) }
}
```

### 4. Navbar Integration
- Show "Exit tutorial" button when `onboarding_phase` is present
- Give navbar `z-index` above driver.js overlay (`z-[1000000001]`) during tutorial
- "Restart tutorial" in settings — deletes practice data, resets phase

### 5. Practice vs Real Mode
- Separate practice (bot customer) from real promises
- Dashboard toggle: Practice / Real
- Metrics calculated independently per mode
- Tutorial always runs in Practice mode

### 6. driver.js Configuration
```javascript
driver({
  showProgress: false,
  allowClose: true,
  overlayOpacity: 0.5,
  stagePadding: 8,
  stageRadius: 8,
  popoverClass: "onboarding-popover",
  overlayColor: "#1e3a5f",
  steps: steps,
  onDestroyed: () => {
    // Clear phase when final tour completes
    if (this.phaseValue === "complete") {
      fetch("/onboarding/complete", { method: "PATCH", headers: { ... } })
    }
  }
})
```

### 7. Testing with Playwright
- Use `capybara-playwright-driver` gem with `type: :feature` specs (not `type: :system` — avoids Rails' `driven_by` conflicts)
- Set `ActiveJob::Base.queue_adapter = :async` so background jobs run
- Dismiss tours in tests via JS DOM removal (Escape/close button unreliable in headless):
```ruby
def dismiss_tour
  return unless page.has_css?(".driver-popover", wait: 3)
  page.execute_script <<~JS
    document.querySelectorAll('.driver-popover, .driver-overlay').forEach(el => el.remove());
    document.querySelectorAll('.driver-active-element').forEach(el => el.classList.remove('driver-active-element'));
    document.body.classList.remove('driver-active', 'driver-fade', 'driver-simple');
    const controller = document.querySelector('[data-controller*="onboarding-tour"]');
    if (controller) {
      const stimController = window.Stimulus?.getControllerForElementAndIdentifier?.(controller, 'onboarding-tour');
      if (stimController?.driverInstance) stimController.driverInstance.destroy();
    }
  JS
  expect(page).not_to have_css(".driver-popover", wait: 5)
end
```
- Run visible: `HEADLESS=false bundle exec rspec`
- Slow motion: `SLOWMO=500 HEADLESS=false bundle exec rspec`
- Handle `turbo_confirm`: `page.execute_script("window.confirm = () => true")`

## Writing Guidelines
- Prefer proverbial simplicity — use the fewest words possible
- One idea per sentence, no filler
- Only add words that have a specific intent
- Auto-fill examples should match placeholder text

## Common Pitfalls
- **Turbo morph doesn't call `connect()`** — use `pageValueChanged()` callback
- **driver.js overlay blocks clicks** — dismiss tour before interacting with page elements
- **`requestAnimationFrame` fires before DOM ready** — check `document.readyState`
- **Status guard checks** — make sure status names match (e.g., `"in_progress"` not `"active"`)
- **Stimulus manifest** — run `bin/rails stimulus:manifest:update` after adding controllers

## Process
1. Write scenarios in plain English first, get approval
2. Implement the happy path
3. Write a Playwright end-to-end spec covering the full flow
4. Add exit/restart functionality
5. Test with `HEADLESS=false SLOWMO=500` to watch it run
