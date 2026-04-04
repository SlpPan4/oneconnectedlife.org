import { Controller } from "@hotwired/stimulus"

// Auto-saves action game settings on change and syncs to the navbar
// audio controller via the settings:saved window event.
export default class extends Controller {
  static targets = ["alertsValue", "tickValue"]

  connect() {
    this.debug = document.querySelector('meta[name="audio-debug"]')?.content === "true"
    this._saveTimeout = null
  }

  // Called on form submit (if a submit button exists)
  save() {
    this._dispatchAndSave()
  }

  // Called on change (selects, checkboxes) and input (range sliders).
  // Debounces rapid slider drags — saves 300ms after the last input event.
  autoSave(event) {
    this._updateDisplayedValues()
    clearTimeout(this._saveTimeout)
    const delay = event.type === "input" ? 300 : 0
    this._saveTimeout = setTimeout(() => this._dispatchAndSave(), delay)
  }

  _updateDisplayedValues() {
    const get = (name) => this.element.querySelector(`[name="action_game_profile[${name}]"]`)?.value
    if (this.hasAlertsValueTarget) this.alertsValueTarget.textContent = `${get("alerts_volume")}%`
    if (this.hasTickValueTarget) this.tickValueTarget.textContent = `${get("tick_volume")}%`
  }

  _dispatchAndSave() {
    const form = this.element

    // Log old → new values when debug is on
    if (this.debug) {
      const get = (name) => form.querySelector(`[name="action_game_profile[${name}]"]`)?.value
      console.log("[audio] settings-sync: saving",
        `freq=${get("ticking_frequency")}`,
        `alerts=${get("alerts_volume")}`,
        `tick=${get("tick_volume")}`)
    }

    // Notify navbar audio controller (data-turbo-permanent) of new values
    window.dispatchEvent(new CustomEvent("settings:saved", { detail: { form } }))

    // Persist to DB
    const formData = new FormData(form)
    const token = document.querySelector('meta[name="csrf-token"]')?.content
    fetch(form.action, {
      method: "PATCH",
      body: formData,
      headers: { "X-CSRF-Token": token, "Accept": "text/vnd.turbo-stream.html" }
    }).then(response => {
      if (response.ok && response.headers.get("content-type")?.includes("turbo-stream")) {
        return response.text()
      }
    }).then(html => {
      if (html) Turbo.renderStreamMessage(html)
    })
  }

  disconnect() {
    clearTimeout(this._saveTimeout)
  }
}
