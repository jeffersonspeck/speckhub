import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, interval: { type: Number, default: 5000 } }

  connect() {
    this.modalOpen = false
    this.collapseOpen = false
    this.handleModalShow = () => { this.modalOpen = true }
    this.handleModalHide = () => { this.modalOpen = false }
    this.handleCollapseShow = () => { this.collapseOpen = true }
    this.handleCollapseHide = () => { this.collapseOpen = false }
    document.addEventListener("show.bs.modal", this.handleModalShow)
    document.addEventListener("hidden.bs.modal", this.handleModalHide)
    document.addEventListener("show.bs.collapse", this.handleCollapseShow)
    document.addEventListener("hidden.bs.collapse", this.handleCollapseHide)

    this.timer = setInterval(() => this.refresh(), this.intervalValue)
  }

  disconnect() {
    clearInterval(this.timer)
    document.removeEventListener("show.bs.modal", this.handleModalShow)
    document.removeEventListener("hidden.bs.modal", this.handleModalHide)
    document.removeEventListener("show.bs.collapse", this.handleCollapseShow)
    document.removeEventListener("hidden.bs.collapse", this.handleCollapseHide)
  }

  async refresh() {
    // A statement's edit modal lives inside the very container this replaces on
    // each poll; refreshing while one is open would wipe out unsaved input. An
    // expanded "ver respostas individuais" collapse would likewise be silently
    // closed from under the researcher, so pause for that too.
    if (document.hidden || this.modalOpen || this.collapseOpen) return

    const response = await fetch(this.urlValue, { headers: { Accept: "text/vnd.turbo-stream.html" } })
    if (!response.ok || !window.Turbo) return

    window.Turbo.renderStreamMessage(await response.text())
  }
}
