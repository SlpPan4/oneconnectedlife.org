import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input"]
  static values = { eodHour: { type: Number, default: 18 } }

  setDeadline({ params: { hours } }) {
    const date = new Date()
    date.setHours(date.getHours() + hours)
    date.setMinutes(Math.ceil(date.getMinutes() / 15) * 15, 0, 0)
    this.#setInput(date)
  }

  setTime({ params: { hour } }) {
    const date = new Date()
    if (date.getHours() >= hour) date.setDate(date.getDate() + 1)
    date.setHours(hour, 0, 0, 0)
    this.#setInput(date)
  }

  setNextDay({ params: { day } }) {
    const date = new Date()
    const daysUntil = (day - date.getDay() + 7) % 7 || 7
    date.setDate(date.getDate() + daysUntil)
    date.setHours(this.eodHourValue, 0, 0, 0)
    this.#setInput(date)
  }

  #setInput(date) {
    const year = date.getFullYear()
    const month = String(date.getMonth() + 1).padStart(2, "0")
    const day = String(date.getDate()).padStart(2, "0")
    const hour = String(date.getHours()).padStart(2, "0")
    const minute = String(date.getMinutes()).padStart(2, "0")
    this.inputTarget.value = `${year}-${month}-${day}T${hour}:${minute}`
  }
}
