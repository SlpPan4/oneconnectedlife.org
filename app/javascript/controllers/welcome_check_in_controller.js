import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

export default class extends Controller {
  static targets = ["step", "scoreGrid", "description", "strategyArea"]
  static values = { token: String, url: String }

  connect() {
    this.currentStep = 1
    this.showStep(1)
  }

  nextStep() {
    this.currentStep++
    this.showStep(this.currentStep)
  }

  selectScore(event) {
    const score = event.currentTarget.dataset.score
    this.score = parseInt(score)

    // Highlight selected
    this.scoreGridTarget.querySelectorAll("button").forEach(btn => {
      btn.classList.remove("ring-2", "ring-gray-800", "bg-gray-800", "text-white")
    })
    event.currentTarget.classList.add("ring-2", "ring-gray-800", "bg-gray-800", "text-white")

    // Save score and advance
    this.saveStep({ score: this.score })
    setTimeout(() => this.nextStep(), 300)
  }

  submitDescription() {
    const description = this.descriptionTarget.value
    this.saveStep({ description })
    this.nextStep()
  }

  welcome() {
    this.saveStep({ step: "welcomed" })
    this.nextStep()
  }

  showStep(n) {
    this.stepTargets.forEach(el => {
      const step = parseInt(el.dataset.step)
      el.classList.toggle("hidden", step !== n)
    })
  }

  async saveStep(data) {
    const formData = new FormData()
    Object.entries(data).forEach(([key, val]) => formData.append(key, val))

    const csrfToken = document.querySelector("meta[name=csrf-token]")?.content
    const response = await fetch(this.urlValue, {
      method: "PATCH",
      headers: {
        "X-CSRF-Token": csrfToken,
        "Accept": "text/vnd.turbo-stream.html, text/html"
      },
      body: formData
    })

    if (response.ok) {
      const contentType = response.headers.get("content-type")
      if (contentType?.includes("turbo-stream")) {
        const html = await response.text()
        Turbo.renderStreamMessage(html)
      }
    }
  }
}
