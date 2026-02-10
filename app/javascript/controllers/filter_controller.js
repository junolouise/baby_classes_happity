import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "submit"]

  connect() {
    if (this.hasSubmitTarget) {
      this.submitTarget.style.display = "none"
    }
  }

  submit() {
    this.formTarget.requestSubmit()
  }

  debounceSubmit() {
    clearTimeout(this._timeout)
    this._timeout = setTimeout(() => this.submit(), 300)
  }

  disconnect() {
    clearTimeout(this._timeout)
  }
}
