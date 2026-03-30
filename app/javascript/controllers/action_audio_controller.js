import { Controller } from "@hotwired/stimulus"

// Sound modes (cycle on click after activation):
//   "all"   — ticking + bells + warnings
//   "bells" — bells + warnings only, no ticking
//   "off"   — no sounds at all
const MODES = ["all", "bells", "off"]

export default class extends Controller {
  static values = {
    bellUrl: String,
    tickUrl: String,
    commitUrl: String,
    warningUrl: String,
    whistleUrl: String,
    bellVolume: { type: Number, default: 70 },
    tickVolume: { type: Number, default: 20 },
    warningVolume: { type: Number, default: 70 },
    tickingFrequency: { type: Number, default: 1 },
    started: { type: Boolean, default: false },
    soundMode: { type: String, default: "all" },
    onBreak: { type: Boolean, default: false }
  }

  // Icons: inactive (grey, before activation), then 3 colored states
  static targets = ["inactiveIcon", "allIcon", "bellsIcon", "offIcon"]

  connect() {
    if (this.element._audioContext) {
      this.audioContext = this.element._audioContext
      this.buffers = this.element._audioBuffers || {}
      this.startedValue = true
      this.soundModeValue = this.element._soundMode || "all"
    } else {
      this.audioContext = null
      this.buffers = {}
    }
  }

  toggle() {
    if (!this.startedValue) {
      this.start()
    } else {
      // Cycle: all → bells → off → all
      const idx = MODES.indexOf(this.soundModeValue)
      this.soundModeValue = MODES[(idx + 1) % MODES.length]
      this.element._soundMode = this.soundModeValue
      this._updateIcons()
    }
  }

  muteTick() {
    if (!this.startedValue) return
    this.onBreakValue = true
  }

  // Called when the settings form saves — reads values from the form and
  // updates the live controller values (bypasses stale data-turbo-permanent)
  syncSettings(event) {
    const form = event.detail?.form || event.target.closest("form") || event.target
    const get = (name) => form.querySelector(`[name="action_game_profile[${name}]"]`)?.value
    const freq = get("ticking_frequency")
    const bell = get("bell_volume")
    const tick = get("tick_volume")
    const warning = get("warning_volume")
    if (freq != null) this.tickingFrequencyValue = parseInt(freq)
    if (bell != null) this.bellVolumeValue = parseInt(bell)
    if (tick != null) this.tickVolumeValue = parseInt(tick)
    if (warning != null) this.warningVolumeValue = parseInt(warning)
  }

  async start() {
    if (this.startedValue) return

    this.audioContext = new (window.AudioContext || window.webkitAudioContext)()
    await this.audioContext.resume()

    const urls = {
      bell: this.bellUrlValue,
      tick: this.tickUrlValue,
      commit: this.commitUrlValue,
      warning: this.warningUrlValue,
      whistle: this.whistleUrlValue
    }

    for (const [name, url] of Object.entries(urls)) {
      if (!url) continue
      try {
        const response = await fetch(url)
        const arrayBuffer = await response.arrayBuffer()
        this.buffers[name] = await this.audioContext.decodeAudioData(arrayBuffer)
      } catch (e) {
        console.warn(`Could not load audio: ${name}`, e)
      }
    }

    this.element._audioContext = this.audioContext
    this.element._audioBuffers = this.buffers
    this.element._soundMode = "all"

    this.startedValue = true
    this.soundModeValue = "all"
    this._updateIcons()
  }

  _updateIcons() {
    const targets = {
      inactive: this.hasInactiveIconTarget ? this.inactiveIconTarget : null,
      all: this.hasAllIconTarget ? this.allIconTarget : null,
      bells: this.hasBellsIconTarget ? this.bellsIconTarget : null,
      off: this.hasOffIconTarget ? this.offIconTarget : null
    }

    // Hide all
    Object.values(targets).forEach(el => { if (el) el.classList.add("hidden") })

    if (!this.startedValue) {
      if (targets.inactive) targets.inactive.classList.remove("hidden")
    } else {
      const active = targets[this.soundModeValue]
      if (active) active.classList.remove("hidden")
    }
  }

  updatePhaseColor(phase) {
    const colors = {
      commit: "text-red-600",
      focus: "text-green-600",
      review: "text-yellow-500",
      relax: "text-blue-600",
      toolate: "text-gray-800"
    }
    // Apply to all colored icons
    const colorTargets = [this.hasAllIconTarget && this.allIconTarget,
                          this.hasBellsIconTarget && this.bellsIconTarget,
                          this.hasOffIconTarget && this.offIconTarget].filter(Boolean)

    colorTargets.forEach(el => {
      Object.values(colors).forEach(c => el.classList.remove(c))
      if (colors[phase]) el.classList.add(colors[phase])
    })
  }

  updateVolume(event) {
    const field = event.target
    const name = field.name.match(/\[(\w+)\]/)?.[1]
    if (name === "bell_volume") this.bellVolumeValue = parseInt(field.value)
    else if (name === "tick_volume") this.tickVolumeValue = parseInt(field.value)
    else if (name === "warning_volume") this.warningVolumeValue = parseInt(field.value)
    this._saveSettings(field.closest("form"))
  }

  updateFrequency(event) {
    this.tickingFrequencyValue = parseInt(event.target.value) || 0
    this._saveSettings(event.target.closest("form"))
  }

  _saveSettings(form) {
    const formData = new FormData(form)
    const token = document.querySelector('meta[name="csrf-token"]')?.content
    fetch(form.action, {
      method: "PATCH",
      body: formData,
      headers: { "X-CSRF-Token": token, "Accept": "text/vnd.turbo-stream.html" }
    })
  }

  handleTick(event) {
    const { elapsed, phase } = event.detail
    this.updatePhaseColor(phase)
    if (!this.startedValue || this.soundModeValue === "off") return

    // Reset break state at the start of a new slot
    if (elapsed === 0) this.onBreakValue = false

    const freq = this.tickingFrequencyValue

    // Phase boundary sounds (play in "all" and "bells" modes)
    if (elapsed === 0) this.play("bell", this.bellVolumeValue)
    else if (elapsed === 22 * 60 + 30) this.play("warning", this.warningVolumeValue)
    else if (elapsed === 23 * 60) this.play("bell", this.bellVolumeValue)
    else if (elapsed === 29 * 60 + 30) this.play("whistle", this.warningVolumeValue)
    // Ticking sounds — only in "all" mode and not on break
    else if (this.soundModeValue === "all" && !this.onBreakValue && freq > 0 && elapsed % freq === 0) {
      if (phase === "commit" || phase === "toolate") {
        this.play("commit", this.tickVolumeValue)
      } else if (phase === "focus" || phase === "review") {
        this.play("tick", this.tickVolumeValue)
      }
    }
  }

  play(name, volumePercent) {
    if (!this.audioContext || !this.buffers[name]) return

    const source = this.audioContext.createBufferSource()
    source.buffer = this.buffers[name]

    const gainNode = this.audioContext.createGain()
    gainNode.gain.value = volumePercent / 100

    source.connect(gainNode)
    gainNode.connect(this.audioContext.destination)
    source.start(0)
  }
}
