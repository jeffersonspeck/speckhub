import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["modal", "recipientId", "recipientName", "body"]

  open(event) {
    event.preventDefault()
    const { userId, userName } = event.params
    this.recipientIdTarget.value = userId
    this.recipientNameTarget.textContent = userName
    this.bodyTarget.value = ""
    window.bootstrap.Modal.getOrCreateInstance(this.modalTarget).show()
  }
}
