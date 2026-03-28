import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["promise", "filterBtn"]
  static values = { default: String }

  connect() {
    this.filter({ params: { status: this.defaultValue || "active" } })
  }

  filter({ params: { status } }) {
    this.currentFilter = status

    this.promiseTargets.forEach(el => {
      if (status === "all") {
        el.style.display = ""
      } else {
        el.style.display = el.dataset.status === "active" ? "" : "none"
      }
    })

    this.filterBtnTargets.forEach(btn => {
      const btnStatus = btn.dataset.promiseFilterStatusParam
      if (btnStatus === status) {
        btn.classList.add("border-blue-500", "bg-blue-50", "text-blue-700")
        btn.classList.remove("border-gray-300", "text-gray-600")
      } else {
        btn.classList.remove("border-blue-500", "bg-blue-50", "text-blue-700")
        btn.classList.add("border-gray-300", "text-gray-600")
      }
    })
  }
}
