import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog"]

  open() {
    this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
  }

  // Close on backdrop click (click on the <dialog> itself, not its children)
  backdropClick(event) {
    if (event.target === this.dialogTarget) {
      this.close()
    }
  }

  // Close on Escape is built into <dialog>, but we also handle it for
  // Turbo Stream responses that want to close the modal after save
  dismiss() {
    this.close()
  }
}
