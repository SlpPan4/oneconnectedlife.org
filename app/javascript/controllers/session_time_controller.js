import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["start", "end"]

  setDuration(event) {
    const hours = parseInt(event.params.hours || 3)
    const startValue = this.startTarget.value
    if (!startValue) return

    const start = new Date(startValue)
    start.setHours(start.getHours() + hours)

    // Format as datetime-local value (YYYY-MM-DDTHH:MM)
    const pad = (n) => String(n).padStart(2, "0")
    this.endTarget.value = `${start.getFullYear()}-${pad(start.getMonth() + 1)}-${pad(start.getDate())}T${pad(start.getHours())}:${pad(start.getMinutes())}`
  }
}
