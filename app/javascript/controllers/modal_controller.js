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

  // Dispatch settings:saved on window so the audio controller can sync
  syncAudioSettings(event) {
    const form = event.target.closest("form") || event.target
    window.dispatchEvent(new CustomEvent("settings:saved", {
      detail: { form }
    }))
  }

  dismiss() {
    this.close()
  }
}
