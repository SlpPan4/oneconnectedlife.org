import { Controller } from "@hotwired/stimulus"

// Manages the day sidebar grid. Currently uses native title tooltips.
// Can be extended with custom tooltip positioning if needed.
export default class extends Controller {
  static targets = ["slot"]
}
