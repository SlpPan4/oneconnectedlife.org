import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

export default class extends Controller {
  static values = { todayUrl: String, prevUrl: String, nextUrl: String }

  today(event) { this.#navigate(event, this.todayUrlValue) }
  prev(event) { this.#navigate(event, this.prevUrlValue) }
  next(event) { this.#navigate(event, this.nextUrlValue) }

  #navigate(event, url) {
    if (event.target.matches("input, textarea, select")) return
    Turbo.visit(url)
  }
}
