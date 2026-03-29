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
    started: { type: Boolean, default: false }
  }

  static targets = ["startButton", "settingsDropdown"]

  connect() {
    this.audioContext = null
    this.buffers = {}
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

    this.startedValue = true
    if (this.hasStartButtonTarget) {
      this.startButtonTarget.hidden = true
    }
    if (this.hasSettingsDropdownTarget) {
      this.settingsDropdownTarget.classList.remove("hidden")
    }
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
    if (!this.startedValue) return

    const { elapsed, phase } = event.detail
    const freq = this.tickingFrequencyValue

    // Phase boundary sounds (using integer seconds to avoid floating point issues)
    if (elapsed === 0) this.play("bell", this.bellVolumeValue)
    else if (elapsed === 22 * 60 + 30) this.play("warning", this.warningVolumeValue)
    else if (elapsed === 23 * 60) this.play("bell", this.bellVolumeValue)
    else if (elapsed === 29 * 60 + 30) this.play("whistle", this.warningVolumeValue)
    // Ticking sounds during commit, focus, and review (until saved)
    else if (freq > 0 && elapsed % freq === 0) {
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
