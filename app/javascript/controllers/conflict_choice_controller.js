import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["hiddenFields", "calendarLabel", "databaseLabel"]

  connect() {
    this.toggle()
  }

  selectCalendar() {
    this.element.querySelector('input[value="calendar"]').checked = true
    this.toggle()
  }

  selectDatabase() {
    this.element.querySelector('input[value="database"]').checked = true
    this.toggle()
  }

  toggle() {
    const selected = this.element.querySelector('input[type="radio"]:checked')?.value
    const useCalendar = selected === "calendar"

    // Enable/disable hidden fields so only calendar-chosen conflicts get submitted
    this.hiddenFieldsTarget.querySelectorAll("input").forEach(input => {
      input.disabled = !useCalendar
    })

    // Visual feedback
    this.calendarLabelTarget.classList.toggle("border-amber-400", useCalendar)
    this.calendarLabelTarget.classList.toggle("bg-amber-50", useCalendar)
    this.calendarLabelTarget.classList.toggle("border-gray-200", !useCalendar)
    this.databaseLabelTarget.classList.toggle("border-amber-400", !useCalendar)
    this.databaseLabelTarget.classList.toggle("bg-amber-50", !useCalendar)
    this.databaseLabelTarget.classList.toggle("border-gray-200", useCalendar)
  }
}
