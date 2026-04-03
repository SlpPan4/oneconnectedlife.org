import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    commitLength: { type: Number, default: 1 },
    hasAktion: { type: Boolean, default: false },
    allowLateCommit: { type: Boolean, default: false },
    reviewCompleted: { type: Boolean, default: false },
    aktionId: Number,
    selectedTab: { type: String, default: "" }  // empty = auto (clock-driven)
  }

  static targets = [
    "time", "phase", "spacer", "clockDisplay",
    "commitForm", "toolateMessage", "reviewForm", "relaxForm",
    "commitPanel", "focusPanel", "tab", "tabBar"
  ]

  connect() {
    this.lastSlot = this._currentSlot()

    // If review is already completed and we're in review phase, jump to relax
    if (this.reviewCompletedValue && this.hasAktionValue) {
      const elapsed = this.secondsIn1800()
      const phase = this.currentPhase(elapsed)
      if (phase === "review") {
        this.selectedTabValue = "relax"
      }
    }

    this.tick()
    this.timer = setInterval(() => this.tick(), 1000)
  }

  disconnect() {
    if (this.timer) clearInterval(this.timer)
  }

  tick() {
    // Detect new 30-min cycle: reset stale state so we show commit, not focus.
    // Also clears the tab lock from the previous cycle's review.
    const slot = this._currentSlot()
    let cycleJustReset = false
    if (slot !== this.lastSlot) {
      this.lastSlot = slot
      this.hasAktionValue = false
      this.selectedTabValue = ""
      cycleJustReset = true
    }

    // Navbar clocks have data-turbo-permanent and keep stale hasAktion values.
    // On every tick, check if a dashboard clock exists with a fresher value.
    // Skip this right after a cycle reset — the dashboard attribute is stale too.
    if (!cycleJustReset && (this.element.id === "navbar-clock" || this.element.id === "navbar-clock-mobile")) {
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
    if (elapsed >= 1770 && !this.hasAktionValue) return "commit"
    return "relax"
  }

  updateDisplay(elapsed, phase) {
    const totalSecDown = 1800 - elapsed
    const actionSecDown = totalSecDown - 300 // time until review starts

    let minDown
    if (phase === "relax" || (phase === "commit" && elapsed >= 1770)) {
      // Relax: countdown to cycle end. Early commit: countdown to new cycle start.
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
    // If a tab is selected, show that panel instead of clock-driven logic
    const activeTab = this.selectedTabValue || null

    if (activeTab && this.hasAktionValue) {
      this._showPanel(activeTab, elapsed)
      this._updateTabs(activeTab, phase)
      return
    }

    // Default clock-driven behavior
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

    // When aktion exists, show the right panel for the current phase
    if (this.hasAktionValue) {
      const showCommit = phase === "commit"
      const showFocus = phase === "focus" || phase === "toolate"
      const showReview = elapsed >= 22 * 60 + 30 && elapsed < 25 * 60
      const showRelax = phase === "relax"

      if (this.hasCommitPanelTarget) this.commitPanelTarget.classList.toggle("hidden", !showCommit)
      if (this.hasFocusPanelTarget) this.focusPanelTarget.classList.toggle("hidden", !showFocus)
      if (this.hasReviewFormTarget) this.reviewFormTarget.classList.toggle("hidden", !showReview)
      if (this.hasRelaxFormTarget) this.relaxFormTarget.classList.toggle("hidden", !showRelax)

      this._updateTabs(phase, phase)
    } else {
      // No aktion — review and relax are always hidden
      if (this.hasReviewFormTarget) this.reviewFormTarget.classList.add("hidden")
      if (this.hasRelaxFormTarget) this.relaxFormTarget.classList.add("hidden")
    }
  }

  _showPanel(tab, elapsed) {
    const panels = {
      commit: this.hasCommitPanelTarget ? this.commitPanelTarget : null,
      focus: this.hasFocusPanelTarget ? this.focusPanelTarget : null,
      review: this.hasReviewFormTarget ? this.reviewFormTarget : null,
      relax: this.hasRelaxFormTarget ? this.relaxFormTarget : null
    }
    Object.entries(panels).forEach(([key, el]) => {
      if (el) el.classList.toggle("hidden", key !== tab)
    })
  }

  _updateTabs(activeTab, clockPhase) {
    if (!this.hasTabTarget) return
    const colors = {
      commit: { bg: "bg-red-100", text: "text-red-700", active: "bg-red-600 text-white" },
      focus: { bg: "bg-green-100", text: "text-green-700", active: "bg-green-600 text-white" },
      review: { bg: "bg-yellow-100", text: "text-yellow-700", active: "bg-yellow-500 text-black" },
      relax: { bg: "bg-blue-100", text: "text-blue-700", active: "bg-blue-600 text-white" }
    }
    // All possible classes to remove
    const allClasses = Object.values(colors).flatMap(c => [...c.bg.split(" "), ...c.text.split(" "), ...c.active.split(" ")])

    this.tabTargets.forEach(tab => {
      const tabName = tab.dataset.tab
      const c = colors[tabName]
      if (!c) return
      allClasses.forEach(cls => tab.classList.remove(cls))

      if (tabName === activeTab) {
        c.active.split(" ").forEach(cls => tab.classList.add(cls))
      } else if (tabName === clockPhase) {
        // Current clock phase but not selected — subtle highlight
        c.bg.split(" ").forEach(cls => tab.classList.add(cls))
        c.text.split(" ").forEach(cls => tab.classList.add(cls))
      } else {
        tab.classList.add("bg-gray-100", "text-gray-500")
      }
    })
  }

  selectTab(event) {
    this.selectedTabValue = event.currentTarget.dataset.tab
  }

  reviewSaved() {
    window.dispatchEvent(new CustomEvent("review:saved"))
  }

  reviewDone() {
    this.selectedTabValue = "relax"
  }

  // Returns which 30-min slot we're in (0 or 1 within the hour)
  _currentSlot() {
    return new Date().getMinutes() < 30 ? 0 : 1
  }

  pad(n) {
    return n < 10 ? "0" + n : "" + n
  }
}
