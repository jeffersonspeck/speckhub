import { Controller } from "@hotwired/stimulus"

// Shows or hides the typed password.
export default class extends Controller {
  static targets = ["input", "button"]

  toggle() {
    const showing = this.inputTarget.type === "text"
    this.inputTarget.type = showing ? "password" : "text"
    this.buttonTarget.setAttribute("aria-pressed", String(!showing))
    this.buttonTarget.setAttribute("aria-label", showing ? this.buttonTarget.dataset.showLabel : this.buttonTarget.dataset.hideLabel)
    this.buttonTarget.querySelector("i")?.classList.toggle("fa-eye", showing)
    this.buttonTarget.querySelector("i")?.classList.toggle("fa-eye-slash", !showing)
    this.inputTarget.focus()
  }
}
