import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    commitLength: { type: Number, default: 3 },
    hasAktion: { type: Boolean, default: false },
    aktionId: Number
  }

  static targets = [
    "time", "phase", "spacer",
    "commitForm", "focusForm", "reviewForm", "relaxForm"
  ]

  connect() {
    this.tick()
    this.timer = setInterval(() => this.tick(), 1000)
  }

  disconnect() {
    if (this.timer) clearInterval(this.timer)
  }

  tick() {
    const elapsed = this.secondsIn1800()
    const phase = this.currentPhase(elapsed)
    this.updateDisplay(elapsed, phase)
    this.updateProgressBar(elapsed)
    this.showPhaseForm(phase)
    this.dispatch("tick", { detail: { elapsed, phase } })
  }

  secondsIn1800() {
    const now = new Date()
    const secs = now.getMinutes() * 60 + now.getSeconds()
    return secs >= 1800 ? secs - 1800 : secs
  }

  currentPhase(elapsed) {
    const commitSecs = this.commitLengthValue * 60
    if (elapsed < commitSecs) {
      return this.hasAktionValue ? "focus" : "commit"
    }
    if (elapsed < 23 * 60) {
      return this.hasAktionValue ? "focus" : "toolate"
    }
    if (elapsed < 25 * 60) return "review"
    return "relax"
  }

  updateDisplay(elapsed, phase) {
    const totalSecDown = 1800 - elapsed
    const actionSecDown = totalSecDown - 300 // time until review starts

    let minDown
    if (phase === "relax") {
      minDown = Math.floor(totalSecDown / 60)
    } else {
      minDown = Math.floor(actionSecDown / 60)
    }
    const secDown = totalSecDown % 60

    const timeStr = `${this.pad(minDown)}:${this.pad(secDown)}`
    const phaseLabel = phase.toUpperCase()

    if (this.hasTimeTarget) {
      this.timeTarget.textContent = timeStr
    }
    if (this.hasPhaseTarget) {
      this.phaseTarget.textContent = phaseLabel
    }

    // Update colors on the element
    const el = this.element
    const colors = {
      commit: "bg-red-600 text-white",
      focus: "bg-green-600 text-white",
      review: "bg-yellow-500 text-black",
      relax: "bg-blue-600 text-white",
      toolate: "bg-gray-800 text-white"
    }
    // Remove all phase classes
    Object.values(colors).forEach(cls => {
      cls.split(" ").forEach(c => el.classList.remove(c))
    })
    // Add current phase classes
    if (colors[phase]) {
      colors[phase].split(" ").forEach(c => el.classList.add(c))
    }
  }

  updateProgressBar(elapsed) {
    if (!this.hasSpacerTarget) return
    const progressBar = this.spacerTarget.parentElement
    if (!progressBar) return
    const fraction = elapsed / 1800
    const width = progressBar.offsetWidth * fraction
    this.spacerTarget.style.width = `${width}px`
  }

  showPhaseForm(phase) {
    const forms = {
      commit: "commitForm",
      toolate: "commitForm",
      focus: "focusForm",
      review: "reviewForm",
      relax: "relaxForm"
    }

    for (const [formPhase, targetName] of Object.entries(forms)) {
      const hasTarget = `has${targetName.charAt(0).toUpperCase() + targetName.slice(1)}Target`
      if (this[hasTarget]) {
        const target = this[`${targetName}Target`]
        if (formPhase === phase) {
          target.classList.remove("hidden")
        } else {
          target.classList.add("hidden")
        }
      }
    }
  }

  pad(n) {
    return n < 10 ? "0" + n : "" + n
  }
}
