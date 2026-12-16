import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["email"]

  fillFromUser(event) {
    if (!this.hasEmailTarget) return
    if (this.emailTarget.value.trim().length > 0) return

    const email = event.detail?.secondary
    if (email) this.emailTarget.value = email
  }
}
