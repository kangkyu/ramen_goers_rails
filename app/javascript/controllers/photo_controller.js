import { Controller } from "@hotwired/stimulus"

// Swaps in a placeholder when a photo fails to load. Photo links go to other
// sites, and some of them expire.
export default class extends Controller {
  static values = { placeholder: String }

  connect() {
    // The photo may have failed before this controller loaded
    if (this.element.complete && this.element.naturalWidth === 0) this.replace()
  }

  replace() {
    if (this.replaced) return

    this.replaced = true
    this.element.alt = ""
    this.element.src = this.placeholderValue
  }
}
