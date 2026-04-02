import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]

  connect() {
    const ianaTz = Intl.DateTimeFormat().resolvedOptions().timeZone
    if (this.hasInputTarget) {
      this.inputTarget.value = ianaTz
    } else {
      this.#checkMismatch(ianaTz)
    }
  }

  update(event) {
    const tz = event.currentTarget.dataset.timezone
    this.#dismissBanner()
    fetch("/settings", {
      method: "PATCH",
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content,
        "Accept": "text/vnd.turbo-stream.html"
      },
      body: `user[timezone]=${encodeURIComponent(tz)}`
    }).then(() => {
      Turbo.visit(window.location.href, { action: "replace" })
    })
  }

  dismiss() {
    this.#dismissBanner()
  }

  // private

  #checkMismatch(ianaTz) {
    const meta = document.querySelector('meta[name="user-timezone"]')
    if (!meta) return

    const userTz = meta.content
    if (userTz === ianaTz) return

    this.#showBanner(userTz, ianaTz)
  }

  #showBanner(userTz, browserTz) {
    if (document.getElementById("timezone-banner")) return
    const banner = document.createElement("div")
    banner.id = "timezone-banner"
    banner.className = "bg-blue-50 border-b border-blue-200 text-blue-800 text-sm py-2 px-4 text-center"
    banner.innerHTML = `
      Your timezone is set to <strong>${userTz}</strong>, but your browser says <strong>${browserTz}</strong>.
      <button data-action="timezone#update" data-timezone="${browserTz}"
              class="underline cursor-pointer font-medium ml-1">Update to ${browserTz}</button>
      <button data-action="timezone#dismiss"
              class="text-blue-500 cursor-pointer ml-2">Dismiss</button>
    `
    document.body.insertBefore(banner, document.body.firstChild)
  }

  #dismissBanner() {
    document.getElementById("timezone-banner")?.remove()
  }
}
