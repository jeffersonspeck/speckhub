import { Controller } from "@hotwired/stimulus"

// Silently saves the participant's in-progress answers as a draft while they
// fill out the form, so switching tabs or a slow connection never loses what
// they already typed. It never validates completeness: only the explicit
// "submit" button does that (native `required` on the score radios).
export default class extends Controller {
  static targets = ["status"]
  static values = { delay: { type: Number, default: 1500 } }

  connect() {
    this.timeout = null
    this.dirty = false
    this.handleChange = () => this.markDirty()
    this.handleSubmit = () => { this.dirty = false }
    this.handleBeforeUnload = (event) => this.warnIfDirty(event)
    this.element.addEventListener("input", this.handleChange)
    this.element.addEventListener("change", this.handleChange)
    this.element.addEventListener("submit", this.handleSubmit)
    window.addEventListener("beforeunload", this.handleBeforeUnload)
  }

  disconnect() {
    clearTimeout(this.timeout)
    this.element.removeEventListener("input", this.handleChange)
    this.element.removeEventListener("change", this.handleChange)
    this.element.removeEventListener("submit", this.handleSubmit)
    window.removeEventListener("beforeunload", this.handleBeforeUnload)
  }

  markDirty() {
    this.dirty = true
    this.schedule()
  }

  schedule() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.save(), this.delayValue)
  }

  // Browsers ignore any custom text here and show their own generic warning;
  // setting returnValue is still what's required to trigger that prompt.
  warnIfDirty(event) {
    if (!this.dirty) return
    event.preventDefault()
    event.returnValue = ""
  }

  async save() {
    const formData = new FormData(this.element)

    try {
      const response = await fetch(this.element.action, {
        method: "POST",
        body: formData,
        headers: { Accept: "application/json" },
        credentials: "same-origin"
      })

      if (!response.ok) return

      const data = await response.json()
      this.dirty = false
      if (this.hasStatusTarget) this.statusTarget.textContent = data.message
    } catch {
      // A failed background save is not worth interrupting the participant for;
      // the explicit draft/submit buttons remain the reliable fallback.
    }
  }
}
