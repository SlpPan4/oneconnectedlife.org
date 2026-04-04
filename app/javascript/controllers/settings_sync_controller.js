import { Controller } from "@hotwired/stimulus"

// Dispatches settings:saved on window after Turbo finishes rendering,
// so data-turbo-permanent elements (navbar clock) pick up new values.
export default class extends Controller {
  connect() {
    this._handler = () => {
      window.dispatchEvent(new CustomEvent("settings:saved", {
        detail: { form: this.element }
      }))
    }
    document.addEventListener("turbo:load", this._handler, { once: true })
    // Also fire immediately for non-Turbo navigations (e.g., full page load)
    if (document.readyState === "complete") {
      setTimeout(() => this._handler?.(), 0)
    }
  }

  disconnect() {
    if (this._handler) {
      document.removeEventListener("turbo:load", this._handler)
      this._handler = null
    }
  }
}
