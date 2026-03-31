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
    breakMusicTracks: { type: Array, default: [] },
    breakMusicEnabled: { type: Boolean, default: true },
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
    if (this.element._audioContext) {
      this.audioContext = this.element._audioContext
      this.buffers = this.element._audioBuffers || {}
      this.breakMusicBuffers = this.element._breakMusicBuffers || {}
      this.startedValue = true
      this.soundModeValue = this.element._soundMode || "all"
      this._breakMusicSource = this.element._breakMusicSource || null
      this._breakMusicGain = this.element._breakMusicGain || null
      this._breakMusicPlaying = this.element._breakMusicPlaying || false
      this._currentTrack = this.element._currentTrack || null
    } else {
      this.audioContext = null
      this.buffers = {}
      this.breakMusicBuffers = {}
      this._breakMusicSource = null
      this._breakMusicGain = null
      this._breakMusicPlaying = false
      this._currentTrack = null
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
      if (this.soundModeValue === "off") this._stopBreakMusic()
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
    const getChecked = (name) => form.querySelector(`[name="action_game_profile[${name}]"]`)?.checked
    const freq = get("ticking_frequency")
    const alerts = get("alerts_volume")
    const tick = get("tick_volume")
    const breakMusic = getChecked("break_music_enabled")
    console.log("[audio] syncSettings:", { freq, alerts, tick, breakMusic, form: !!form })
    if (freq != null) this.tickingFrequencyValue = parseInt(freq)
    if (alerts != null) this.alertsVolumeValue = parseInt(alerts)
    if (tick != null) this.tickVolumeValue = parseInt(tick)
    if (breakMusic != null) this.breakMusicEnabledValue = breakMusic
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
    this.element._breakMusicBuffers = this.breakMusicBuffers
    this.element._soundMode = "all"

    this.startedValue = true
    this.soundModeValue = "all"
    this._updateIcons()

    // Pre-load one break music track in background
    this._loadRandomBreakTrack()
  }

  async _loadRandomBreakTrack() {
    const tracks = this.breakMusicTracksValue
    if (!tracks.length) return

    // Pick a random track that isn't loaded yet, or any random one if all loaded
    const unloaded = tracks.filter(t => !this.breakMusicBuffers[t.url])
    const track = unloaded.length > 0
      ? unloaded[Math.floor(Math.random() * unloaded.length)]
      : null
    if (!track) return // all loaded

    try {
      const response = await fetch(track.url)
      const arrayBuffer = await response.arrayBuffer()
      this.breakMusicBuffers[track.url] = { buffer: await this.audioContext.decodeAudioData(arrayBuffer), artist: track.artist, title: track.title }
      this.element._breakMusicBuffers = this.breakMusicBuffers
      console.log(`[audio] loaded break track: ${track.title}`)
    } catch (e) {
      console.warn(`Could not load break music: ${track.title}`, e)
    }
  }

  _startBreakMusic() {
    if (this._breakMusicPlaying) return
    if (!this.breakMusicEnabledValue) return
    if (this.soundModeValue === "off") return

    // Pick a random loaded track
    const loadedKeys = Object.keys(this.breakMusicBuffers)
    if (loadedKeys.length === 0) {
      this._loadRandomBreakTrack()
      return
    }

    const key = loadedKeys[Math.floor(Math.random() * loadedKeys.length)]
    const track = this.breakMusicBuffers[key]

    const source = this.audioContext.createBufferSource()
    source.buffer = track.buffer

    const gainNode = this.audioContext.createGain()
    gainNode.gain.value = Math.sqrt(this.alertsVolumeValue / 100)

    source.connect(gainNode)
    gainNode.connect(this.audioContext.destination)
    source.start(0)

    this._breakMusicSource = source
    this._breakMusicGain = gainNode
    this._breakMusicPlaying = true
    this._breakMusicFaded = false
    this._currentTrack = track

    // Persist across Turbo navigation
    this.element._breakMusicSource = source
    this.element._breakMusicGain = gainNode
    this.element._breakMusicPlaying = true
    this.element._currentTrack = track

    // Dispatch on window so the dashboard (separate DOM tree) can hear it
    window.dispatchEvent(new CustomEvent("action-audio:trackStarted", { detail: { artist: track.artist, title: track.title } }))

    console.log(`[audio] break music started: ${track.artist} — ${track.title}`)

    source.onended = () => {
      this._breakMusicPlaying = false
      this.element._breakMusicPlaying = false
      this._currentTrack = null
      this.element._currentTrack = null
      window.dispatchEvent(new CustomEvent("action-audio:trackEnded"))
    }

    // Pre-load another track for next break
    this._loadRandomBreakTrack()
  }

  _fadeBreakMusic() {
    if (!this._breakMusicPlaying || !this._breakMusicGain || this._breakMusicFaded) return
    this._breakMusicFaded = true
    const currentVolume = this._breakMusicGain.gain.value
    this._breakMusicGain.gain.linearRampToValueAtTime(currentVolume * 0.5, this.audioContext.currentTime + 2)
    console.log("[audio] break music fading to 50%")
  }

  _stopBreakMusic() {
    if (!this._breakMusicPlaying || !this._breakMusicSource) return
    try {
      this._breakMusicSource.stop()
    } catch (e) { /* already stopped */ }
    this._breakMusicPlaying = false
    this._breakMusicSource = null
    this._breakMusicGain = null
    this._currentTrack = null
    this.element._breakMusicPlaying = false
    this.element._breakMusicSource = null
    this.element._breakMusicGain = null
    this.element._currentTrack = null
    this.dispatch("trackEnded")
    console.log("[audio] break music stopped")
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
    })
  }

  handleTick(event) {
    const { elapsed, phase } = event.detail
    // Debug: log state every 5 seconds (before any guard)
    if (elapsed % 5 === 0) {
      console.log("[audio] handleTick:", { elapsed, phase, started: this.startedValue, mode: this.soundModeValue, freq: this.tickingFrequencyValue, tickVol: this.tickVolumeValue, onBreak: this.onBreakValue })
    }
    this.updatePhaseColor(phase)
    if (!this.startedValue || this.soundModeValue === "off") return

    // Reset break state at the start of a new slot
    if (elapsed === 0) {
      this.onBreakValue = false
      this._stopBreakMusic()
    }

    // Break music: start at relax phase, fade at 30s before end, hard stop at boundary
    if (phase === "relax" && !this._breakMusicPlaying && elapsed === 25 * 60) {
      this._startBreakMusic()
    }
    // Fade to 50% at 29:30 (30 seconds before slot end)
    if (elapsed === 29 * 60 + 30) {
      this._fadeBreakMusic()
    }
    // Hard stop — belt and suspenders (also caught by elapsed === 0 above)
    if (elapsed >= 1799 && this._breakMusicPlaying) {
      this._stopBreakMusic()
    }

    const freq = this.tickingFrequencyValue

    // Phase boundary sounds (play in "all" and "bells" modes)
    if (elapsed === 0) this.play("bell", this.alertsVolumeValue)
    else if (elapsed === 22 * 60 + 30) this.play("warning", this.alertsVolumeValue)
    else if (elapsed === 23 * 60) this.play("bell", this.alertsVolumeValue)
    else if (elapsed === 29 * 60 + 30) this.play("whistle", this.alertsVolumeValue)
    // Ticking sounds — only in "all" mode and not on break
    // Boost volume at lower frequencies so isolated ticks remain audible
    else if (this.soundModeValue === "all" && !this.onBreakValue && freq > 0 && elapsed % freq === 0) {
      const boosted = Math.min(this.tickVolumeValue * Math.sqrt(freq), 100)
      if (phase === "commit" || phase === "toolate") {
        console.log("[audio] tick:", { elapsed, freq, volume: boosted, sound: "commit" })
        this.play("commit", boosted)
      } else if (phase === "focus" || phase === "review") {
        console.log("[audio] tick:", { elapsed, freq, volume: boosted, sound: "tick" })
        this.play("tick", boosted)
      }
    }
  }

  play(name, volumePercent) {
    if (!this.audioContext || !this.buffers[name]) return

    const source = this.audioContext.createBufferSource()
    source.buffer = this.buffers[name]

    const gainNode = this.audioContext.createGain()
    // Square-root curve: maps slider % to perceived loudness
    // (linear gain 0.2 is -14dB, barely audible; sqrt(0.2)=0.45 is much clearer)
    gainNode.gain.value = Math.sqrt(volumePercent / 100)

    source.connect(gainNode)
    gainNode.connect(this.audioContext.destination)
    source.start(0)
  }
}
