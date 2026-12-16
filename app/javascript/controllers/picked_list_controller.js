import { Controller } from "@hotwired/stimulus"

// Collects several choices of one autocomplete field, each with its own hidden input.
export default class extends Controller {
  static targets = ["list", "template"]

  add(event) {
    const field = event.target
    if (!event.detail?.text || !field.value) return

    if (!this.listTarget.querySelector(`input[value="${CSS.escape(field.value)}"]`)) {
      const item = this.templateTarget.content.firstElementChild.cloneNode(true)
      item.querySelector("input").value = field.value
      item.querySelector("strong").textContent = event.detail.text
      item.querySelector("small").textContent = event.detail.secondary
      this.listTarget.appendChild(item)
    }
    field.value = ""
    field.closest(".autocomplete-field").querySelector("input[type=search]").value = ""
  }

  remove(event) {
    event.currentTarget.closest("[data-picked]").remove()
  }
}
