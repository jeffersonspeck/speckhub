import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "list", "hint"]

  connect() {
    this.entries = []
    this.onDragOver = this.onDragOver.bind(this)
    this.onDragLeave = this.onDragLeave.bind(this)
    this.onDrop = this.onDrop.bind(this)
    this.onPaste = this.onPaste.bind(this)
    this.onInputChange = this.onInputChange.bind(this)

    this.element.addEventListener("dragover", this.onDragOver)
    this.element.addEventListener("dragleave", this.onDragLeave)
    this.element.addEventListener("drop", this.onDrop)
    this.element.addEventListener("paste", this.onPaste)
    this.inputTarget.addEventListener("change", this.onInputChange)
  }

  disconnect() {
    this.entries.forEach((entry) => entry.previewUrl && URL.revokeObjectURL(entry.previewUrl))
  }

  onDragOver(event) {
    event.preventDefault()
    this.element.classList.add("is-dragover")
  }

  onDragLeave(event) {
    if (event.target === this.element) this.element.classList.remove("is-dragover")
  }

  onDrop(event) {
    event.preventDefault()
    this.element.classList.remove("is-dragover")
    this.addFiles(event.dataTransfer?.files)
  }

  onPaste(event) {
    const items = event.clipboardData?.items
    if (!items) return

    const pasted = Array.from(items)
      .filter((item) => item.kind === "file")
      .map((item) => item.getAsFile())
      .filter(Boolean)

    if (pasted.length) {
      event.preventDefault()
      this.addFiles(pasted)
    }
  }

  onInputChange() {
    this.addFiles(this.inputTarget.files)
  }

  removeFile(event) {
    const index = Number(event.currentTarget.dataset.index)
    const [removed] = this.entries.splice(index, 1)
    if (removed?.previewUrl) URL.revokeObjectURL(removed.previewUrl)

    this.syncInput()
    this.renderList()
  }

  addFiles(fileList) {
    if (!fileList) return

    Array.from(fileList).forEach((file) => {
      const duplicate = this.entries.some((entry) => (
        entry.file.name === file.name && entry.file.size === file.size && entry.file.lastModified === file.lastModified
      ))
      if (duplicate) return

      const previewUrl = file.type.startsWith("image/") ? URL.createObjectURL(file) : null
      this.entries.push({ file, previewUrl })
    })

    this.syncInput()
    this.renderList()
  }

  syncInput() {
    const transfer = new DataTransfer()
    this.entries.forEach((entry) => transfer.items.add(entry.file))
    this.inputTarget.files = transfer.files
  }

  renderList() {
    this.listTarget.innerHTML = ""

    this.entries.forEach((entry, index) => {
      const item = document.createElement("div")
      item.className = "attachment-preview"

      if (entry.previewUrl) {
        const img = document.createElement("img")
        img.src = entry.previewUrl
        item.appendChild(img)
      } else {
        const icon = document.createElement("div")
        icon.className = "attachment-preview-icon"
        icon.innerHTML = "<i class=\"fas fa-file\"></i>"
        item.appendChild(icon)
      }

      const name = document.createElement("span")
      name.className = "attachment-preview-name"
      name.textContent = entry.file.name
      item.appendChild(name)

      const remove = document.createElement("button")
      remove.type = "button"
      remove.className = "attachment-preview-remove"
      remove.dataset.index = String(index)
      remove.dataset.action = "click->attachment-dropzone#removeFile"
      remove.setAttribute("aria-label", "Remover anexo")
      remove.innerHTML = "<i class=\"fas fa-times\"></i>"
      item.appendChild(remove)

      this.listTarget.appendChild(item)
    })

    if (this.hasHintTarget) this.hintTarget.classList.toggle("d-none", this.entries.length > 0)
  }
}
