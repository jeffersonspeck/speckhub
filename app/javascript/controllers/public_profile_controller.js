import { Controller } from "@hotwired/stimulus"

// Tabs of the journey (without fade, so a panel is never left blank), the button that shows
// every item of a list and the buttons that copy a link.
export default class extends Controller {
  static targets = ["tab", "panel"]

  connect() {
    const fromHash = window.location.hash && this.tabFor(window.location.hash.slice(1))
    if (fromHash) this.activate(fromHash, false)
  }

  selectTab(event) {
    this.activate(event.currentTarget, false)
  }

  moveTab(event) {
    const keys = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }
    const tabs = this.tabTargets
    let index = tabs.indexOf(event.currentTarget)

    if (event.key in keys) index = (index + keys[event.key] + tabs.length) % tabs.length
    else if (event.key === "Home") index = 0
    else if (event.key === "End") index = tabs.length - 1
    else return

    event.preventDefault()
    this.activate(tabs[index], true)
  }

  openTab(event) {
    const tab = this.tabFor(event.currentTarget.dataset.tab)
    if (!tab) return

    event.preventDefault()
    this.activate(tab, false)
    tab.scrollIntoView({ behavior: "smooth", block: "center" })
  }

  activate(tab, focus) {
    this.tabTargets.forEach((candidate) => {
      const selected = candidate === tab
      candidate.classList.toggle("is-active", selected)
      candidate.setAttribute("aria-selected", String(selected))
      candidate.tabIndex = selected ? 0 : -1
    })
    this.panelTargets.forEach((panel) => { panel.hidden = panel.id !== tab.getAttribute("aria-controls") })
    if (focus) tab.focus()
  }

  tabFor(panelId) {
    return this.tabTargets.find((tab) => tab.getAttribute("aria-controls") === panelId)
  }

  showAll(event) {
    const button = event.currentTarget
    const panel = button.closest("[role=tabpanel]") || this.element
    const extra = panel.querySelectorAll("[data-public-profile-extra]")
    extra.forEach((row) => { row.hidden = false })
    button.remove()
    extra[0]?.querySelector("a, button")?.focus()
  }

  async copyLink(event) {
    const button = event.currentTarget
    const url = new URL(button.dataset.url, window.location.origin).toString()
    try {
      await navigator.clipboard.writeText(url)
    } catch (_error) {
      window.prompt("", url)
      return
    }
    const icon = button.querySelector("i")
    icon?.classList.replace("fa-link", "fa-check")
    button.classList.add("is-copied")
    setTimeout(() => {
      icon?.classList.replace("fa-check", "fa-link")
      button.classList.remove("is-copied")
    }, 1600)
  }
}
