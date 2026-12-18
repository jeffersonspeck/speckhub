import { Controller } from "@hotwired/stimulus"

const plain = (text) => text.normalize("NFD").replace(/\p{Diacritic}/gu, "").toLowerCase()

// The Lattes curation screen: filter the entries, change many of them at once and keep the counter right.
export default class extends Controller {
  static targets = ["row", "section", "destination", "visibility", "query", "view", "count", "summary", "applyButton"]
  static values = { skip: String }

  connect() {
    this.refresh()
  }

  filter() {
    const query = plain(this.hasQueryTarget ? this.queryTarget.value.trim() : "")
    const view = this.hasViewTarget ? this.viewTarget.value : "all"

    this.rowTargets.forEach((row) => {
      const matchesQuery = !query || plain(row.textContent).includes(query)
      row.hidden = !matchesQuery || !this.matchesView(row, view)
    })
    this.sectionTargets.forEach((section) => {
      section.hidden = !section.querySelector("[data-lattes-curation-target='row']:not([hidden])")
    })
  }

  matchesView(row, view) {
    const state = row.dataset.state
    if (view === "imported") return state === "imported"
    if (view === "similar") return state === "similar"
    if (view === "pending") {
      const select = row.querySelector(".lattes-destination")
      return state !== "imported" && select && select.value !== this.skipValue
    }
    return true
  }

  // A bulk selector in a section header acts on that section; the one in the toolbar on every visible row.
  bulkDestination(event) {
    this.applyToRows(event, ".lattes-destination")
  }

  bulkVisibility(event) {
    this.applyToRows(event, ".lattes-visibility")
  }

  applyToRows(event, selector) {
    const value = event.target.value
    if (!value) return

    const scope = event.target.closest("[data-lattes-curation-target='section']") || this.element
    scope.querySelectorAll("[data-lattes-curation-target='row']").forEach((row) => {
      if (row.hidden) return
      const select = row.querySelector(selector)
      if (select && [...select.options].some((option) => option.value === value)) select.value = value
    })
    event.target.value = ""
    this.refresh()
  }

  refresh() {
    let count = 0
    this.destinationTargets.forEach((select) => {
      const skipped = select.value === this.skipValue
      select.closest("[data-lattes-curation-target='row']")?.classList.toggle("is-skipped", skipped)
      if (!skipped) count += 1
    })

    if (this.hasCountTarget) this.countTarget.textContent = count
    if (this.hasSummaryTarget) this.summaryTarget.textContent = this.counterLabel(count)
    if (this.hasApplyButtonTarget) this.applyButtonTarget.disabled = count === 0
  }

  counterLabel(count) {
    const labels = document.getElementById("lattes-counter-labels")
    if (!labels) return ""
    return count === 1 ? labels.dataset.one : labels.dataset.other.replace("__COUNT__", count)
  }

  ignoreEnter(event) {
    if (event.key === "Enter") event.preventDefault()
  }
}
