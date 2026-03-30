import { Controller } from "@hotwired/stimulus"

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
    tickMuted: { type: Boolean, default: false },
    onBreak: { type: Boolean, default: false }
  }

  static targets = ["mutedIcon", "unmutedIcon", "tickMutedIcon"]

  connect() {
    // Restore audio state that survives Turbo navigation (data-turbo-permanent
    // preserves the DOM element, but Stimulus reconnects the controller losing JS state)
    if (this.element._audioContext) {
      this.audioContext = this.element._audioContext
      this.buffers = this.element._audioBuffers || {}
      this.startedValue = true
      this.tickMutedValue = this.element._tickMuted || false
    } else {
      this.audioContext = null
      this.buffers = {}
    }
  }

  // Single click handler: start audio if not started, toggle tick mute if started
  toggle() {
    if (!this.startedValue) {
      this.start()
    } else {
      this.tickMutedValue = !this.tickMutedValue
      this.element._tickMuted = this.tickMutedValue
      this._updateIcons()
    }
  }

  muteTick() {
    if (!this.startedValue) return
    this.onBreakValue = true
  }

  async start() {
    if (this.startedValue) return

    this.audioContext = new (window.AudioContext || window.webkitAudioContext)()
    await this.audioContext.resume()

    // Load all audio buffers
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

    // Persist on the DOM element so state survives Stimulus reconnect
    this.element._audioContext = this.audioContext
    this.element._audioBuffers = this.buffers

    this.startedValue = true
    this._updateIcons()
  }

  _updateIcons() {
    if (!this.startedValue) {
      // Not started: show muted icon only
      if (this.hasMutedIconTarget) this.mutedIconTarget.classList.remove("hidden")
      if (this.hasUnmutedIconTarget) this.unmutedIconTarget.classList.add("hidden")
      if (this.hasTickMutedIconTarget) this.tickMutedIconTarget.classList.add("hidden")
      return
    }

    if (this.tickMutedValue) {
      // Tick-muted: show colored speaker-with-X
      if (this.hasMutedIconTarget) this.mutedIconTarget.classList.add("hidden")
      if (this.hasUnmutedIconTarget) this.unmutedIconTarget.classList.add("hidden")
      if (this.hasTickMutedIconTarget) this.tickMutedIconTarget.classList.remove("hidden")
    } else {
      // Fully unmuted: show colored speaker-with-waves
      if (this.hasMutedIconTarget) this.mutedIconTarget.classList.add("hidden")
      if (this.hasUnmutedIconTarget) this.unmutedIconTarget.classList.remove("hidden")
      if (this.hasTickMutedIconTarget) this.tickMutedIconTarget.classList.add("hidden")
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
    // Apply phase color to both unmuted and tick-muted icons
    const targets = []
    if (this.hasUnmutedIconTarget) targets.push(this.unmutedIconTarget)
    if (this.hasTickMutedIconTarget) targets.push(this.tickMutedIconTarget)

    targets.forEach(el => {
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
    if (!this.startedValue) return
    const freq = this.tickingFrequencyValue

    // Reset break state at the start of a new slot
    if (elapsed === 0) this.onBreakValue = false

    // Phase boundary sounds (always play, even when tick-muted or on break)
    if (elapsed === 0) this.play("bell", this.bellVolumeValue)
    else if (elapsed === 22 * 60 + 30) this.play("warning", this.warningVolumeValue)
    else if (elapsed === 23 * 60) this.play("bell", this.bellVolumeValue)
    else if (elapsed === 29 * 60 + 30) this.play("whistle", this.warningVolumeValue)
    // Ticking sounds — skip when user muted OR on break after review
    else if (freq > 0 && !this.tickMutedValue && !this.onBreakValue && elapsed % freq === 0) {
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
