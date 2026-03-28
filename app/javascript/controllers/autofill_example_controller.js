import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  fill(event) {
    event.preventDefault()

    this.setValue("#promise_title", "Go to the gym once in the next 48 hours")
    this.setValue("#promise_conditions_of_satisfaction", "Did a 30-minute circuit and some foot balancing")
    this.setValue("#promise_so_that", "I build a consistent exercise habit")

    // Select Fernando as customer
    const customerSelect = document.getElementById("promise_customer_id")
    if (customerSelect) {
      const fernandoOption = Array.from(customerSelect.options).find(o => o.text.includes("Practice"))
      if (fernandoOption) customerSelect.value = fernandoOption.value
    }

    // Set deadline to 2 days
    const deadlineBtn = document.querySelector("[data-deadline-picker-hours-param='48']")
    if (deadlineBtn) deadlineBtn.click()
  }

  setValue(selector, value) {
    const el = document.querySelector(selector)
    if (el) {
      el.value = value
      el.dispatchEvent(new Event("input", { bubbles: true }))
    }
  }
}
