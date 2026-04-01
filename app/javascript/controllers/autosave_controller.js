import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { successEvent: String }

  connect() {
    this.timeout = null
  }

  disconnect() {
    if (this.timeout) clearTimeout(this.timeout)
  }

  save(event) {
    if (this.timeout) clearTimeout(this.timeout)

    const delay = event.target.matches("textarea") ? 500 : 0
    this.timeout = setTimeout(() => this.submit(), delay)
  }

  submit() {
    const form = this.element
    const data = new FormData(form)

    if (this.hasSuccessEventValue) {
      window.dispatchEvent(new CustomEvent(this.successEventValue))
    }

    fetch(form.action, {
      method: form.method === "get" ? "GET" : "POST",
      body: data,
      headers: {
        "Accept": "text/vnd.turbo-stream.html",
        "X-CSRF-Token": document.querySelector("meta[name='csrf-token']")?.content
      }
    })
  }
}
