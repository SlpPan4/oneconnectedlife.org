import { Controller } from "@hotwired/stimulus"

// Listens for break music track events from the action-audio controller
// and displays the current track artist + title on the break screen.
export default class extends Controller {
  static targets = ["display", "artist", "title"]

  connect() {
    this._onTrackStarted = (e) => this.show(e.detail)
    this._onTrackEnded = () => this.hide()
    window.addEventListener("action-audio:trackStarted", this._onTrackStarted)
    window.addEventListener("action-audio:trackEnded", this._onTrackEnded)
  }

  disconnect() {
    window.removeEventListener("action-audio:trackStarted", this._onTrackStarted)
    window.removeEventListener("action-audio:trackEnded", this._onTrackEnded)
  }

  show({ artist, title }) {
    if (this.hasArtistTarget) this.artistTarget.textContent = artist
    if (this.hasTitleTarget) this.titleTarget.textContent = title
    if (this.hasDisplayTarget) this.displayTarget.classList.remove("hidden")
  }

  hide() {
    if (this.hasDisplayTarget) this.displayTarget.classList.add("hidden")
  }
}
