import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    // window.bootstrap may not be assigned yet at connect time (it is imported
    // after the controllers module in application.js), so defer to the next tick.
    setTimeout(() => {
      this.openFromHash()
      this.reopenModalWithErrors()
    }, 0)
  }

  reopenModalWithErrors() {
    const modal = document.getElementById("new-update-modal")
    if (!modal || modal.dataset.openOnLoad !== "true" || !window.bootstrap) return

    window.bootstrap.Modal.getOrCreateInstance(modal).show()
  }

  openFromHash() {
    const hash = window.location.hash
    if (!hash) return

    let target
    try {
      target = document.querySelector(hash)
    } catch {
      return
    }
    if (!target) return

    const item = target.closest("[data-timeline-item]")
    if (!item || !window.bootstrap) return

    const collapseEl = item.querySelector(".collapse")
    if (collapseEl) window.bootstrap.Collapse.getOrCreateInstance(collapseEl, { toggle: false }).show()

    requestAnimationFrame(() => target.scrollIntoView({ behavior: "smooth", block: "center" }))
  }
}
