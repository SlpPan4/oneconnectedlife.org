import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    commitLength: { type: Number, default: 1 },
    hasAktion: { type: Boolean, default: false },
    allowLateCommit: { type: Boolean, default: false },
    aktionId: Number
  }

  static targets = [
    "time", "phase", "spacer", "clockDisplay",
    "commitForm", "toolateMessage", "reviewForm", "relaxForm"
  ]

  connect() {
    this.tick()
    this.timer = setInterval(() => this.tick(), 1000)
  }

  disconnect() {
    if (this.timer) clearInterval(this.timer)
  }

  tick() {
    // Navbar clocks have data-turbo-permanent and keep stale hasAktion values.
    // On every tick, check if a dashboard clock exists with a fresher value.
    if (this.element.id === "navbar-clock" || this.element.id === "navbar-clock-mobile") {
      const dashboard = document.querySelector('[data-controller~="action-clock"]:not(#navbar-clock):not(#navbar-clock-mobile)')
      if (dashboard && dashboard.dataset.actionClockHasAktionValue === "true") {
        this.hasAktionValue = true
      }
    }

    const elapsed = this.secondsIn1800()
    const phase = this.currentPhase(elapsed)
    this.updateDisplay(elapsed, phase)
    this.updateProgressBar(elapsed)
    this.showPhaseForm(phase, elapsed)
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
      if (this.hasAktionValue) return "focus"
      return this.allowLateCommitValue ? "commit" : "toolate"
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

    // Update colors on the clock display element (not the whole page)
    const el = this.hasClockDisplayTarget ? this.clockDisplayTarget : this.element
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
    const fraction = elapsed / 1800

    // Update in-element spacer target if present
    if (this.hasSpacerTarget) {
      const progressBar = this.spacerTarget.parentElement
      if (progressBar) {
        this.spacerTarget.style.width = `${progressBar.offsetWidth * fraction}px`
      }
    }

    // Update the global navbar progress bar (outside this controller's element)
    const globalSpacer = document.getElementById("progress-spacer")
    if (globalSpacer) {
      const bar = globalSpacer.parentElement
      if (bar) {
        globalSpacer.style.width = `${bar.offsetWidth * fraction}px`
      }
    }
  }

  showPhaseForm(phase, elapsed) {
    // Commit form vs toolate message
    if (this.hasCommitFormTarget && this.hasToolateMessageTarget) {
      if (phase === "toolate") {
        this.commitFormTarget.classList.add("hidden")
        this.toolateMessageTarget.classList.remove("hidden")
      } else {
        this.commitFormTarget.classList.remove("hidden")
        this.toolateMessageTarget.classList.add("hidden")
      }
    }

    // Review: show 30 seconds early (at 22:30) so it appears with the warning sound
    const showReview = elapsed >= 22 * 60 + 30 && elapsed < 25 * 60
    if (this.hasReviewFormTarget) {
      if (showReview) {
        this.reviewFormTarget.classList.remove("hidden")
      } else {
        this.reviewFormTarget.classList.add("hidden")
      }
    }

    // Relax: show during relax phase
    if (this.hasRelaxFormTarget) {
      if (phase === "relax") {
        this.relaxFormTarget.classList.remove("hidden")
      } else {
        this.relaxFormTarget.classList.add("hidden")
      }
    }
  }

  reviewSaved() {
    window.dispatchEvent(new CustomEvent("review:saved"))
  }

  pad(n) {
    return n < 10 ? "0" + n : "" + n
  }
}
