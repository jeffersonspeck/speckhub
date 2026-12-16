import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { key: String }

  open(event) {
    event.preventDefault()

    const modalElement = document.getElementById("help-modal")
    if (!modalElement || !window.bootstrap) return

    const title = modalElement.querySelector("#help-modal-title")
    const body = modalElement.querySelector("#help-modal-body")
    body.innerHTML = ""

    fetch(`/help/${this.keyValue}`, { headers: { "X-Requested-With": "XMLHttpRequest" } })
      .then(response => response.text())
      .then(html => {
        const temp = document.createElement("div")
        temp.innerHTML = html
        const wrapper = temp.firstElementChild
        title.textContent = wrapper?.dataset.helpTitle || ""
        body.innerHTML = wrapper ? wrapper.innerHTML : html
      })

    window.bootstrap.Modal.getOrCreateInstance(modalElement).show()
  }
}
