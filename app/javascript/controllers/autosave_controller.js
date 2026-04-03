import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { completeWhen: String, lockTab: String, completeEvent: String }

  connect() {
    this.timeout = null
  }

  disconnect() {
    if (this.timeout) clearTimeout(this.timeout)
  }

  save(event) {
    if (this.timeout) clearTimeout(this.timeout)

    // Lock the parent clock's tab so the form doesn't get yanked away mid-edit
    if (this.hasLockTabValue) {
      const clock = this.element.closest("[data-controller~='action-clock']")
      if (clock) {
        const ctrl = window.Stimulus.getControllerForElementAndIdentifier(clock, "action-clock")
        if (ctrl) ctrl.selectedTabValue = this.lockTabValue
      }
    }

    // Check "complete" synchronously so listeners (e.g., mute ticking) fire
    // before the next setInterval tick — no race with setTimeout(submit, 0).
    this._checkComplete()

    const delay = event.target.matches("textarea") ? 500 : 0
    this.timeout = setTimeout(() => this.submit(), delay)
  }

  _checkComplete() {
    if (!this.hasCompleteWhenValue) return
    const form = this.element
    const fields = this.completeWhenValue.split(",").map(f => f.trim())
    const allFilled = fields.every(name => {
      const el = form.querySelector(`[name="${name}"]`)
      return el && el.value !== ""
    })
    if (allFilled) {
      window.dispatchEvent(new CustomEvent("review:saved"))
    }
  }

  saveAndComplete(event) {
    event.preventDefault()
    if (this.hasCompleteEventValue) {
      window.dispatchEvent(new CustomEvent(this.completeEventValue))
    }
    this.submit({ done: true })
  }

  submit(options = {}) {
    const form = this.element
    const data = new FormData(form)
    if (options.done) data.append("done", "1")

    fetch(form.action, {
      method: form.method === "get" ? "GET" : "POST",
      body: data,
      headers: {
        "Accept": "text/vnd.turbo-stream.html",
        "X-CSRF-Token": document.querySelector("meta[name='csrf-token']")?.content
      }
    }).then(response => {
      if (response.ok && response.headers.get("content-type")?.includes("turbo-stream")) {
        return response.text()
      }
    }).then(html => {
      if (html) Turbo.renderStreamMessage(html)
    })
  }
}
