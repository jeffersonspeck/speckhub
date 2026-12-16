import { Controller } from "@hotwired/stimulus"

const COOKIE_NAME = "cookie_consent_ack"

export default class extends Controller {
  connect() {
    if (!document.cookie.split("; ").includes(`${COOKIE_NAME}=1`)) {
      this.element.hidden = false
    }
  }

  accept() {
    document.cookie = `${COOKIE_NAME}=1; max-age=31536000; path=/; samesite=lax`
    this.element.hidden = true
  }

  learnMore(event) {
    event.preventDefault()
    const modalElement = document.getElementById("privacyModal")
    if (!modalElement || !window.bootstrap) return

    modalElement.addEventListener("shown.bs.modal", () => {
      document.getElementById("cookies")?.scrollIntoView({ block: "start" })
    }, { once: true })
    window.bootstrap.Modal.getOrCreateInstance(modalElement).show()
  }
}
