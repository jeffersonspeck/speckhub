import { Controller } from "@hotwired/stimulus"

// Opens a card beside a date of the radar and points out the other dates of the same item.
export default class extends Controller {
  static targets = ["blip", "card"]

  connect() {
    this.close = this.close.bind(this)
    document.addEventListener("turbo:before-cache", this.close)
  }

  disconnect() {
    document.removeEventListener("turbo:before-cache", this.close)
    this.close()
  }

  blipTargetConnected(blip) {
    blip.addEventListener("pointerenter", (event) => { if (event.pointerType !== "touch") this.open(blip) })
    blip.addEventListener("pointerleave", (event) => { if (event.pointerType !== "touch") this.close() })
    blip.addEventListener("focus", () => { if (blip.matches(":focus-visible")) this.open(blip) })
    blip.addEventListener("blur", this.close.bind(this))
    blip.addEventListener("keydown", (event) => { if (event.key === "Escape") this.close() })
    // Without a pointer to hover with, the first tap opens the card and the second the item.
    blip.addEventListener("click", (event) => {
      if (event.pointerType !== "touch" || this.current === blip) return

      event.preventDefault()
      this.open(blip)
    })
  }

  open(blip) {
    const Popover = window.bootstrap?.Popover
    const card = this.cardTargets.find((template) => template.dataset.item === blip.dataset.item)
    if (!Popover || !card || this.current === blip) return

    this.close()
    this.current = blip
    const content = card.content.firstElementChild.cloneNode(true)
    content.querySelector(`[data-date="${blip.dataset.date}"]`)?.classList.add("is-current")
    this.popover = new Popover(blip, {
      content, html: true, trigger: "manual", animation: false, customClass: "radar-popover",
      placement: blip.dataset.side, fallbackPlacements: ["right", "left", "bottom", "top"], offset: [0, 10]
    })
    this.popover.show()
    this.element.classList.add("is-pointing")
    this.blipTargets.forEach((other) => other.classList.toggle("is-related", other.dataset.item === blip.dataset.item))
  }

  close() {
    this.popover?.dispose()
    this.popover = this.current = null
    this.element.classList.remove("is-pointing")
    this.blipTargets.forEach((blip) => blip.classList.remove("is-related"))
  }
}
