import { Controller } from "@hotwired/stimulus"

// Opens and closes a native <dialog>
export default class extends Controller {
  static targets = ["dialog"]

  open() {
    this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
  }

  // A click on the backdrop lands on the <dialog> itself, not on its content
  closeOnBackdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }

  // Keep Turbo from caching the page with the dialog open
  disconnect() {
    if (this.hasDialogTarget && this.dialogTarget.open) this.close()
  }
}
