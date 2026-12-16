import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, kind: String, name: String }

  open(event) {
    event.preventDefault()

    const modalElement = document.getElementById("attachment-viewer-modal")
    if (!modalElement || !window.bootstrap) return

    const title = modalElement.querySelector("#attachment-viewer-title")
    const body = modalElement.querySelector("#attachment-viewer-body")
    title.textContent = this.nameValue
    body.innerHTML = ""

    if (this.kindValue === "image") {
      const img = document.createElement("img")
      img.src = this.urlValue
      img.alt = this.nameValue
      img.className = "attachment-viewer-image"
      img.addEventListener("click", () => img.classList.toggle("is-zoomed"))
      body.appendChild(img)
    } else if (this.kindValue === "pdf") {
      const frame = document.createElement("iframe")
      frame.src = this.urlValue
      frame.title = this.nameValue
      frame.className = "attachment-viewer-frame"
      body.appendChild(frame)
    } else {
      return
    }

    window.bootstrap.Modal.getOrCreateInstance(modalElement).show()
  }
}
