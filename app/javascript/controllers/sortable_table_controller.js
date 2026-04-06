import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["header", "body"]

  sort(event) {
    const th = event.currentTarget
    const col = parseInt(th.dataset.col)
    const type = th.dataset.sortType || "string"
    const currentDir = th.dataset.sortDir || "none"
    const newDir = currentDir === "asc" ? "desc" : "asc"

    // Reset all headers
    this.headerTargets.forEach(h => {
      h.dataset.sortDir = "none"
      h.querySelector("[data-sort-arrow]")?.remove()
    })

    // Set active header
    th.dataset.sortDir = newDir
    th.insertAdjacentHTML("beforeend", `<span data-sort-arrow class="ml-1 text-gray-400">${newDir === "asc" ? "↑" : "↓"}</span>`)

    const rows = Array.from(this.bodyTarget.querySelectorAll("tr"))
    rows.sort((a, b) => {
      const aVal = a.children[col]?.textContent.trim().toLowerCase() || ""
      const bVal = b.children[col]?.textContent.trim().toLowerCase() || ""
      if (type === "number") {
        return newDir === "asc" ? (parseFloat(aVal) || 0) - (parseFloat(bVal) || 0) : (parseFloat(bVal) || 0) - (parseFloat(aVal) || 0)
      }
      return newDir === "asc" ? aVal.localeCompare(bVal) : bVal.localeCompare(aVal)
    })
    rows.forEach(row => this.bodyTarget.appendChild(row))
  }
}
