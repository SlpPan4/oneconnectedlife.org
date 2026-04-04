import { Controller } from "@hotwired/stimulus"

// Dispatches settings:saved on window when the form submits,
// so data-turbo-permanent elements (navbar clock) pick up new values
// before Turbo processes the redirect.
export default class extends Controller {
  save() {
    window.dispatchEvent(new CustomEvent("settings:saved", {
      detail: { form: this.element }
    }))
  }
}
