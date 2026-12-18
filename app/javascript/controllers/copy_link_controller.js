import { Controller } from "@hotwired/stimulus"

// Copies a link to the clipboard and confirms it on the button for a moment.
// <button data-controller="copy-link" data-copy-link-url-value="https://..." data-copy-link-copied-value="Copied"
//         data-action="copy-link#copy"><i class="fas fa-link"></i><span data-copy-link-target="label">Copy link</span></button>
export default class extends Controller {
  static targets = ["label"]
  static values = { url: String, copied: String }

  async copy(event) {
    event.preventDefault()
    const url = new URL(this.urlValue, window.location.origin).toString()
    try {
      await navigator.clipboard.writeText(url)
    } catch (_error) {
      window.prompt("", url)
      return
    }
    this.showCopied()
  }

  showCopied() {
    const icon = this.element.querySelector("i")
    const label = this.hasLabelTarget ? this.labelTarget : null
    const original = label?.textContent
    icon?.classList.replace("fa-link", "fa-check")
    if (label && this.copiedValue) label.textContent = this.copiedValue
    this.element.classList.add("btn-success")
    clearTimeout(this.timer)
    this.timer = setTimeout(() => {
      icon?.classList.replace("fa-check", "fa-link")
      if (label && original) label.textContent = original
      this.element.classList.remove("btn-success")
    }, 1800)
  }

  disconnect() {
    clearTimeout(this.timer)
  }
}
