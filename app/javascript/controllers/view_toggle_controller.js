import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["grid", "list", "gridBtn", "listBtn"]

  connect() {
    const saved = localStorage.getItem("videoView")
    if (saved === "list") this.showList()
  }

  showGrid() {
    this.gridTarget.classList.remove("hidden")
    this.listTarget.classList.add("hidden")
    this.gridBtnTarget.classList.add("bg-gray-200", "text-gray-900")
    this.gridBtnTarget.classList.remove("text-gray-500")
    this.listBtnTarget.classList.remove("bg-gray-200", "text-gray-900")
    this.listBtnTarget.classList.add("text-gray-500")
    localStorage.setItem("videoView", "grid")
  }

  showList() {
    this.gridTarget.classList.add("hidden")
    this.listTarget.classList.remove("hidden")
    this.listBtnTarget.classList.add("bg-gray-200", "text-gray-900")
    this.listBtnTarget.classList.remove("text-gray-500")
    this.gridBtnTarget.classList.remove("bg-gray-200", "text-gray-900")
    this.gridBtnTarget.classList.add("text-gray-500")
    localStorage.setItem("videoView", "list")
  }
}
