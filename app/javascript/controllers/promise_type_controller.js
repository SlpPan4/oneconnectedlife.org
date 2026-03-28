import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["customerLabel"]

  update(event) {
    const type = event.target.value
    this.customerLabelTarget.textContent = type === "self" ? "Accountability partner" : "Customer"
  }
}
