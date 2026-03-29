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
    tickingFrequency: { type: Number, default: 0 },
    started: { type: Boolean, default: false }
  }

  static targets = ["startButton"]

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
      this.startButtonTarget.classList.add("hidden")
    }
  }

  handleTick(event) {
    if (!this.startedValue) return

    const { elapsed, phase } = event.detail
    const freq = this.tickingFrequencyValue

    // Phase boundary sounds
    const minute = elapsed / 60
    if (elapsed === 0) this.play("bell", this.bellVolumeValue)
    else if (minute === 22.5) this.play("warning", this.warningVolumeValue)
    else if (elapsed === 23 * 60) this.play("bell", this.bellVolumeValue)
    else if (minute === 29.5) this.play("whistle", this.warningVolumeValue)
    // Ticking sounds (only if frequency > 0)
    else if (freq > 0 && elapsed % freq === 0) {
      if (phase === "commit" || phase === "toolate") {
        this.play("commit", this.tickVolumeValue)
      } else if (phase === "focus") {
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
