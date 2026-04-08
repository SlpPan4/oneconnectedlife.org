import { Controller } from "@hotwired/stimulus"

// Spreadsheet-style inline editing for table cells.
// Click a cell to edit, Enter/blur to save, Escape to cancel.
//
// Usage:
//   <td data-controller="inline-edit"
//       data-inline-edit-url-value="/admin/modules/promise_tracker"
//       data-inline-edit-field-value="visibility"
//       data-inline-edit-type-value="select"
//       data-inline-edit-options-value='["public","hidden"]'>
//     <span data-inline-edit-target="display">public</span>
//   </td>

export default class extends Controller {
  static targets = ["display"]
  static values = {
    url: String,
    field: String,
    model: { type: String, default: "module_setting" },  // model name for param key
    type: { type: String, default: "text" },   // "text", "select", or "textarea"
    options: { type: Array, default: [] }
  }

  connect() {
    this.editing = false
    this.element.style.cursor = "pointer"
  }

  edit(event) {
    if (this.editing) return
    this.editing = true

    const current = this.displayTarget.textContent.trim()
    this.originalValue = current

    if (this.typeValue === "select") {
      this._createSelect(current)
    } else if (this.typeValue === "textarea") {
      this._createTextarea(current)
    } else {
      this._createInput(current)
    }
  }

  _createInput(current) {
    const input = document.createElement("input")
    input.type = "text"
    input.value = current
    input.className = "w-full px-2 py-1 text-sm border border-blue-400 rounded outline-none focus:ring-2 focus:ring-blue-300"
    input.addEventListener("keydown", (e) => this._handleKey(e))
    input.addEventListener("blur", () => this._save())

    this.displayTarget.classList.add("hidden")
    this.element.appendChild(input)
    input.focus()
    input.select()
    this.inputEl = input
  }

  _createTextarea(current) {
    const textarea = document.createElement("textarea")
    textarea.value = current
    textarea.rows = 3
    textarea.className = "w-full px-2 py-1 text-sm border border-blue-400 rounded outline-none focus:ring-2 focus:ring-blue-300"
    textarea.addEventListener("keydown", (e) => {
      if (e.key === "Escape") { e.preventDefault(); this._cancel() }
      if (e.key === "Enter" && e.metaKey) { e.preventDefault(); this._save() }
    })
    textarea.addEventListener("blur", () => this._save())

    this.displayTarget.classList.add("hidden")
    this.element.appendChild(textarea)
    textarea.focus()
    this.inputEl = textarea
  }

  _createSelect(current) {
    const select = document.createElement("select")
    select.className = "w-full px-2 py-1 text-sm border border-blue-400 rounded outline-none focus:ring-2 focus:ring-blue-300"

    this.optionsValue.forEach(opt => {
      const option = document.createElement("option")
      option.value = opt
      option.textContent = opt
      if (opt === current) option.selected = true
      select.appendChild(option)
    })

    select.addEventListener("keydown", (e) => this._handleKey(e))
    select.addEventListener("blur", () => this._save())
    // select.addEventListener("change", () => this._save()) <-- This event was breaking everything

    this.displayTarget.classList.add("hidden")
    this.element.appendChild(select)
    select.focus()
    this.inputEl = select
  }

  _handleKey(e) {
    if (e.key === "Escape") {
      e.preventDefault()
      this._cancel()
    } else if (e.key === "Enter") {
      e.preventDefault()
      this._save()
    }
  }

  _save() {
    if (!this.editing) return
    const newValue = this.inputEl.value
    this.editing = false

    if (newValue === this.originalValue) {
      this._cleanup(this.originalValue)
      return
    }

    const token = document.querySelector('meta[name="csrf-token"]')?.content
    const body = new FormData()
    body.append(`${this.modelValue}[${this.fieldValue}]`, newValue)

    fetch(this.urlValue, {
      method: "PATCH",
      body: body,
      headers: {
        "X-CSRF-Token": token,
        "Accept": "text/vnd.turbo-stream.html, text/html"
      }
    }).then(response => {
      if (response.ok) {
        this._cleanup(newValue)
        if (response.headers.get("content-type")?.includes("turbo-stream")) {
          return response.text().then(html => Turbo.renderStreamMessage(html))
        }
      } else {
        this._cleanup(this.originalValue)
        // Brief red flash on error
        this.element.classList.add("bg-red-100")
        setTimeout(() => this.element.classList.remove("bg-red-100"), 1000)
      }
    }).catch(() => {
      this._cleanup(this.originalValue)
    })
  }

  _cancel() {
    this.editing = false
    this._cleanup(this.originalValue)
  }

  _cleanup(value) {
    if (this.inputEl) {
      this.inputEl.remove()
      this.inputEl = null
    }
    this.displayTarget.textContent = value
    this.displayTarget.classList.remove("hidden")
  }
}
