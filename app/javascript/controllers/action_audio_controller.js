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
    alertsVolume: { type: Number, default: 70 },
    tickVolume: { type: Number, default: 20 },
    tickingFrequency: { type: Number, default: 1 },
    started: { type: Boolean, default: false },
    soundMode: { type: String, default: "all" },
    onBreak: { type: Boolean, default: false }
  }

  // Icons: inactive (grey, before activation), then 3 colored states
  static targets = ["inactiveIcon", "allIcon", "bellsIcon", "offIcon"]

  connect() {
    this.debug = document.querySelector('meta[name="audio-debug"]')?.content === "true"
    this.activeNodes = 0

    if (this.element._audioContext) {
      this.audioContext = this.element._audioContext
      this.buffers = this.element._audioBuffers || {}
      this.activeNodes = this.element._activeNodes || 0
      this.startedValue = true
      this.soundModeValue = this.element._soundMode || "all"
      this._log("connect: reusing AudioContext, activeNodes:", this.activeNodes)
    } else {
      this.audioContext = null
      this.buffers = {}
      this._log("connect: fresh (no AudioContext yet)")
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
    const alerts = get("alerts_volume")
    const tick = get("tick_volume")
    const old = { freq: this.tickingFrequencyValue, alerts: this.alertsVolumeValue, tick: this.tickVolumeValue }
    if (freq != null) this.tickingFrequencyValue = parseInt(freq)
    if (alerts != null) this.alertsVolumeValue = parseInt(alerts)
    if (tick != null) this.tickVolumeValue = parseInt(tick)
    this._log("syncSettings:", old, "→", { freq: this.tickingFrequencyValue, alerts: this.alertsVolumeValue, tick: this.tickVolumeValue })
  }

  async start() {
    if (this.startedValue) return

    this.audioContext = new (window.AudioContext || window.webkitAudioContext)()
    await this.audioContext.resume()
    this._log("start: AudioContext created, state:", this.audioContext.state)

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
        this._log("start: loaded", name, `(${this.buffers[name].duration.toFixed(2)}s)`)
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
    if (name === "alerts_volume") this.alertsVolumeValue = parseInt(field.value)
    else if (name === "tick_volume") this.tickVolumeValue = parseInt(field.value)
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
    }).then(response => {
      if (response.ok && response.headers.get("content-type")?.includes("turbo-stream")) {
        return response.text()
      }
    }).then(html => {
      if (html) Turbo.renderStreamMessage(html)
    })
  }

  handleTick(event) {
    const { elapsed, phase } = event.detail
    this.updatePhaseColor(phase)
    if (!this.startedValue || this.soundModeValue === "off") {
      this.lastElapsed = elapsed
      return
    }

    // Reset break state at the start of a new slot
    if (elapsed === 0) this.onBreakValue = false

    const prev = this.lastElapsed ?? elapsed
    const freq = this.tickingFrequencyValue

    // Phase boundary sounds (play in "all" and "bells" modes).
    // Use range checks so sounds still fire if setInterval skips a second
    // (e.g. browser tab backgrounded, main thread busy with fetch).
    if (this._crossed(prev, elapsed, 0)) this.play("bell", this.alertsVolumeValue)
    else if (this._crossed(prev, elapsed, 22 * 60 + 30)) this.play("warning", this.alertsVolumeValue)
    else if (this._crossed(prev, elapsed, 23 * 60)) this.play("bell", this.alertsVolumeValue)
    else if (this._crossed(prev, elapsed, 29 * 60 + 30)) this.play("whistle", this.alertsVolumeValue)
    // Ticking sounds — only in "all" mode and not on break
    else if (this.soundModeValue === "all" && !this.onBreakValue && freq > 0 && elapsed % freq === 0) {
      if (phase === "commit" || phase === "toolate" || phase === "review") {
        this.play("commit", this.tickVolumeValue)
      } else if (phase === "focus") {
        this.play("tick", this.tickVolumeValue)
      }
    }

    this.lastElapsed = elapsed
  }

  // Returns true if the boundary second was crossed (or hit exactly) between
  // prev and elapsed. Handles the 1799→0 wraparound at cycle boundaries.
  _crossed(prev, elapsed, boundary) {
    if (elapsed >= boundary && prev < boundary) return true
    // Wraparound: prev was near end of cycle, elapsed is at start
    if (boundary === 0 && elapsed < prev) return true
    return false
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

    this.activeNodes++
    this.element._activeNodes = this.activeNodes

    source.onended = () => {
      source.disconnect()
      gainNode.disconnect()
      this.activeNodes--
      this.element._activeNodes = this.activeNodes
    }

    this._log("play:", name, "gain:", (volumePercent / 100).toFixed(2), "activeNodes:", this.activeNodes)
  }

  _log(...args) {
    if (this.debug) console.log("[audio]", ...args)
  }
}
