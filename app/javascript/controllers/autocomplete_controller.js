import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "value", "results"]
  static values = {
    url: String,
    minLength: { type: Number, default: 1 },
    allowCreate: { type: Boolean, default: false },
    createUrl: String,
    createLabel: { type: String, default: "Criar" },
    messageLabel: { type: String, default: "" },
    browse: { type: Boolean, default: false },
    strict: { type: Boolean, default: false },
    strictMessage: { type: String, default: "" }
  }

  connect() {
    this.activeIndex = -1
    this.abortController = null
    this.inputTarget.setAttribute("aria-expanded", "false")
    this.form = this.element.closest("form")
    this.boundValidateSubmission = this.validateSubmission.bind(this)
    this.form?.addEventListener("submit", this.boundValidateSubmission)
    // Dragging the scrollbar of the list must not take the focus away and close it.
    if (this.browseValue) this.resultsTarget.addEventListener("mousedown", (event) => event.preventDefault())
  }

  disconnect() {
    this.abortController?.abort()
    clearTimeout(this.timer)
    this.form?.removeEventListener("submit", this.boundValidateSubmission)
  }

  // With a choice already made, the whole list is shown so it can be changed.
  browse() {
    if (this.browseValue) this.load(this.valueTarget.value ? "" : this.inputTarget.value.trim())
  }

  leave() {
    if (!this.browseValue) return

    this.abortController?.abort()
    clearTimeout(this.timer)
    this.close()
  }

  search() {
    this.valueTarget.value = ""
    this.inputTarget.setCustomValidity("")
    clearTimeout(this.timer)
    const query = this.inputTarget.value.trim()
    if (query.length < this.minLengthValue && !this.browseValue) return this.close()

    this.timer = setTimeout(() => this.load(query), 250)
  }

  async load(query) {
    this.abortController?.abort()
    this.abortController = new AbortController()
    const url = new URL(this.urlValue, window.location.origin)
    url.searchParams.set("q", query)

    try {
      const response = await fetch(url, { headers: { Accept: "application/json" }, signal: this.abortController.signal })
      if (!response.ok) throw new Error("autocomplete request failed")
      const payload = await response.json()
      this.lastQuery = query
      this.render(payload.results || [])
    } catch (error) {
      if (error.name !== "AbortError") this.close()
    }
  }

  render(results) {
    this.activeIndex = -1
    const isUserResource = /\/autocomplete\/users(\?|$)/.test(this.urlValue)
    this.resultsTarget.replaceChildren(...results.map((result, index) => {
      const button = document.createElement("button")
      button.type = "button"
      button.className = "autocomplete-option"
      button.dataset.action = "mousedown->autocomplete#select"
      button.dataset.autocompleteId = result.id
      button.dataset.autocompleteText = result.text
      button.dataset.autocompleteSecondary = result.secondary || ""
      button.dataset.index = index
      button.setAttribute("role", "option")
      button.innerHTML = `<strong></strong>${result.secondary ? "<small></small>" : ""}`
      button.querySelector("strong").textContent = result.text
      if (result.secondary) button.querySelector("small").textContent = result.secondary
      if (!isUserResource) return button

      const row = document.createElement("div")
      row.className = "autocomplete-option-row"
      row.appendChild(button)

      const messageButton = document.createElement("button")
      messageButton.type = "button"
      messageButton.className = "autocomplete-message-btn"
      messageButton.title = this.messageLabelValue
      messageButton.setAttribute("aria-label", this.messageLabelValue)
      messageButton.innerHTML = '<i class="fas fa-paper-plane"></i>'
      messageButton.dataset.action = "mousedown->message-composer#open"
      messageButton.dataset.messageComposerUserIdParam = result.id
      messageButton.dataset.messageComposerUserNameParam = result.text
      row.appendChild(messageButton)

      return row
    }))

    if (results.length === 0 && this.allowCreateValue && this.lastQuery) {
      const button = document.createElement("button")
      button.type = "button"
      button.className = "autocomplete-option autocomplete-create-option"
      button.dataset.action = "mousedown->autocomplete#createAndSelect"
      button.textContent = `${this.createLabelValue} "${this.lastQuery}"`
      this.resultsTarget.replaceChildren(button)
      this.resultsTarget.hidden = false
      this.inputTarget.setAttribute("aria-expanded", "true")
      return
    }

    this.resultsTarget.hidden = results.length === 0
    this.inputTarget.setAttribute("aria-expanded", results.length > 0 ? "true" : "false")
  }

  async createAndSelect(event) {
    event.preventDefault()
    const query = this.lastQuery
    if (!query) return

    try {
      const response = await fetch(this.createUrlValue, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Accept: "application/json",
          "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]')?.content
        },
        body: JSON.stringify({ name: query })
      })
      const payload = await response.json()
      if (!response.ok) throw new Error(payload.error || "create failed")

      this.valueTarget.value = payload.id
      this.inputTarget.value = payload.text
      this.inputTarget.setCustomValidity("")
      this.close()
      this.valueTarget.dispatchEvent(new CustomEvent("change", { bubbles: true, detail: { text: payload.text, secondary: "" } }))
    } catch (error) {
      this.close()
    }
  }

  select(event) {
    event.preventDefault()
    const option = event.currentTarget
    this.valueTarget.value = option.dataset.autocompleteId
    this.inputTarget.value = option.dataset.autocompleteText
    this.inputTarget.setCustomValidity("")
    this.close()
    this.valueTarget.dispatchEvent(new CustomEvent("change", {
      bubbles: true,
      detail: { text: option.dataset.autocompleteText, secondary: option.dataset.autocompleteSecondary || "" }
    }))
  }

  keydown(event) {
    const options = [...this.resultsTarget.querySelectorAll(".autocomplete-option")]
    if (event.key === "Escape") return this.close()
    if (!["ArrowDown", "ArrowUp", "Enter"].includes(event.key) || options.length === 0) return

    event.preventDefault()
    if (event.key === "Enter" && this.activeIndex >= 0) return options[this.activeIndex].dispatchEvent(new MouseEvent("mousedown", { bubbles: true }))
    this.activeIndex = event.key === "ArrowDown" ? Math.min(this.activeIndex + 1, options.length - 1) : Math.max(this.activeIndex - 1, 0)
    options.forEach((option, index) => option.classList.toggle("is-active", index === this.activeIndex))
    options[this.activeIndex]?.scrollIntoView({ block: "nearest" })
  }

  validate() {
    if (this.valueTarget.required && !this.valueTarget.value) this.inputTarget.setCustomValidity(this.inputTarget.dataset.requiredMessage)
    else if (this.unpicked) this.inputTarget.setCustomValidity(this.strictMessageValue)
    else this.inputTarget.setCustomValidity("")
  }

  get unpicked() {
    return this.strictValue && !this.valueTarget.value && this.inputTarget.value.trim() !== ""
  }

  validateSubmission(event) {
    this.validate()
    if ((this.valueTarget.required && !this.valueTarget.value) || this.unpicked) {
      event.preventDefault()
      this.inputTarget.reportValidity()
      this.inputTarget.focus()
    }

  }
  close() {
    this.resultsTarget.hidden = true
    this.resultsTarget.replaceChildren()
    this.inputTarget.setAttribute("aria-expanded", "false")
    this.activeIndex = -1
  }
}
