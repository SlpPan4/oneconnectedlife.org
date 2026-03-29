import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content", "trigger"]

  toggle() {
    this.contentTargets.forEach(el => el.classList.toggle("hidden"))
    this.triggerTargets.forEach(el => el.classList.toggle("hidden"))
  }

  closeIfOutside(event) {
    if (this.element.tagName === "DETAILS" && this.element.open && !this.element.contains(event.target)) {
      this.element.open = false
    }
  }
}
