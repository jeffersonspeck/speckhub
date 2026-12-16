import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["name", "email"]

  fillFromUser(event) {
    const hasUser = event.target.value.trim().length > 0

    if (this.hasNameTarget) {
      if (hasUser && this.nameTarget.value.trim().length === 0) {
        const name = event.detail?.text
        if (name) this.nameTarget.value = name
      }
      this.nameTarget.required = !hasUser
    }

    if (this.hasEmailTarget) this.emailTarget.required = !hasUser
  }
}
