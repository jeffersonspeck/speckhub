import { Controller } from "@hotwired/stimulus"

const IMAGE_TYPES = ["image/png", "image/jpeg", "image/webp", "image/gif"]
const IMAGE_MAX_SIZE = 10 * 1024 * 1024
const MESSAGES = {
  "pt-BR": {
    invalid: "Envie uma imagem PNG, JPG, WebP ou GIF de até 10 MB.",
    failed: "Não foi possível enviar a imagem."
  },
  en: {
    invalid: "Send a PNG, JPG, WebP or GIF image of up to 10 MB.",
    failed: "The image could not be sent."
  }
}

export default class extends Controller {
  connect() {
    this.initializeEditor()
  }

  disconnect() {
    this.quill = null
    this.toolbarElement?.remove()
    this.wrapper?.remove()
    this.toolbarElement = null
    this.wrapper = null
    if (this.element) {
      this.element.style.display = ""
      delete this.element.dataset.richTextInitialized
    }
  }

  initializeEditor() {
    if (!window.Quill || !this.element.id || this.element.dataset.richTextInitialized) return

    this.element.dataset.richTextInitialized = "true"
    this.element.style.display = "none"

    const researchProjectId = this.element.dataset.researchProjectId

    this.imageUploadUrl = researchProjectId ? `/research_projects/${researchProjectId}/images` : "/editor_images"
    this.toolbarElement = this.buildToolbar(!!researchProjectId)
    this.element.insertAdjacentElement("afterend", this.toolbarElement)

    this.wrapper = document.createElement("div")
    this.wrapper.style.minHeight = `${Math.max((this.element.rows || 6) * 24, 160)}px`
    this.toolbarElement.insertAdjacentElement("afterend", this.wrapper)

    this.quill = new window.Quill(this.wrapper, {
      theme: "snow",
      placeholder: this.element.placeholder || "",
      modules: {
        toolbar: { container: this.toolbarElement },
        // Pasted and dropped image files are sent as files instead of becoming base64 text.
        uploader: { mimetypes: IMAGE_TYPES, handler: (range, files) => this.uploadFiles(range, files) }
      }
    })

    this.quill.root.innerHTML = this.element.value || ""

    const toolbar = this.quill.getModule("toolbar")
    toolbar.addHandler("image", () => this.chooseImage())
    toolbar.addHandler("video", () => this.insertVideoEmbed())
    this.toolbarElement.querySelector(".js-image-library")?.addEventListener("click", () => this.pickExistingImage(researchProjectId))

    this.quill.on("text-change", () => {
      const html = this.quill.root.innerHTML
        .replace(/<span class="ql-cursor">.*?<\/span>/g, "")
        .replace(/&nbsp;/g, " ")
      this.element.value = html === "<p><br></p>" ? "" : html
      this.element.dispatchEvent(new Event("input", { bubbles: true }))
      if (html.includes("data:image/")) this.uploadInlineImages()
    })
    if ((this.element.value || "").includes("data:image/")) this.uploadInlineImages()
  }

  buildToolbar(withLibrary) {
    const toolbar = document.createElement("div")
    toolbar.innerHTML = `
      <span class="ql-formats">
        <select class="ql-header"><option value="1"></option><option value="2"></option><option value="3"></option><option selected></option></select>
      </span>
      <span class="ql-formats">
        <button type="button" class="ql-bold"></button>
        <button type="button" class="ql-italic"></button>
        <button type="button" class="ql-underline"></button>
        <button type="button" class="ql-strike"></button>
      </span>
      <span class="ql-formats">
        <select class="ql-align"></select>
      </span>
      <span class="ql-formats">
        <button type="button" class="ql-list" value="ordered"></button>
        <button type="button" class="ql-list" value="bullet"></button>
      </span>
      <span class="ql-formats">
        <button type="button" class="ql-link"></button>
        <button type="button" class="ql-image"></button>
        ${withLibrary ? '<button type="button" class="js-image-library" title="Imagem já enviada">🖼</button>' : ""}
        <button type="button" class="ql-video" title="Inserir vídeo (YouTube/Vimeo)"></button>
      </span>
      <span class="ql-formats">
        <button type="button" class="ql-clean"></button>
      </span>
    `
    return toolbar
  }

  insertVideoEmbed() {
    const input = window.prompt("Cole o link do YouTube/Vimeo ou o código de incorporação (iframe):")
    if (!input) return

    const embedUrl = this.extractVideoEmbedUrl(input)
    if (!embedUrl) {
      window.alert("Não reconheci um link válido do YouTube ou Vimeo.")
      return
    }

    const range = this.quill.getSelection(true)
    this.quill.insertEmbed(range.index, "video", embedUrl, "user")
    this.quill.setSelection(range.index + 1)
  }

  extractVideoEmbedUrl(input) {
    const iframeMatch = input.match(/<iframe[^>]*\ssrc=["']([^"']+)["']/i)
    const raw = (iframeMatch ? iframeMatch[1] : input).trim()

    const youtubeMatch =
      raw.match(/youtube\.com\/watch\?.*[?&]v=([\w-]{11})/) ||
      raw.match(/youtu\.be\/([\w-]{11})/) ||
      raw.match(/youtube\.com\/embed\/([\w-]{11})/) ||
      raw.match(/youtube\.com\/shorts\/([\w-]{11})/)
    if (youtubeMatch) return `https://www.youtube.com/embed/${youtubeMatch[1]}`

    const vimeoMatch = raw.match(/vimeo\.com\/(?:video\/)?(\d+)/)
    if (vimeoMatch) return `https://player.vimeo.com/video/${vimeoMatch[1]}`

    return null
  }

  chooseImage() {
    const range = this.quill.getSelection(true)
    const input = document.createElement("input")
    input.type = "file"
    input.accept = IMAGE_TYPES.join(",")
    input.addEventListener("change", () => this.uploadFiles(range, Array.from(input.files)))
    input.click()
  }

  async uploadFiles(range, files) {
    let index = range?.index ?? this.quill.getLength()
    for (const file of files) {
      if (!IMAGE_TYPES.includes(file.type) || file.size > IMAGE_MAX_SIZE) {
        window.alert(this.message("invalid"))
        continue
      }
      try {
        const url = await this.uploadImage(file)
        this.quill.insertEmbed(index, "image", url, "user")
        index += 1
        this.quill.setSelection(index)
      } catch (_error) {
        window.alert(this.message("failed"))
      }
    }
  }

  async uploadImage(file) {
    const formData = new FormData()
    formData.append("file", file, file.name || "imagem")

    const response = await fetch(this.imageUploadUrl, {
      method: "POST",
      body: formData,
      headers: { "X-CSRF-Token": this.csrfToken(), Accept: "application/json" },
      credentials: "same-origin"
    })

    if (!response.ok) throw new Error("upload failed")

    const data = await response.json()
    if (!data.location) throw new Error("upload failed")
    return data.location
  }

  // Images pasted inside copied HTML (from Word or a web page) come as base64; each one is sent
  // as a file and swapped for its link. When that fails the server still converts it on save.
  async uploadInlineImages() {
    if (this.uploadingInline) return
    this.uploadingInline = true
    try {
      const images = Array.from(this.quill.root.querySelectorAll('img[src^="data:image/"]'))
      for (const image of images) {
        const blob = this.dataUrlToBlob(image.getAttribute("src"))
        if (!blob || !IMAGE_TYPES.includes(blob.type) || blob.size > IMAGE_MAX_SIZE) continue

        const url = await this.uploadImage(new File([blob], `imagem.${blob.type.split("/")[1]}`, { type: blob.type })).catch(() => null)
        const blot = url && window.Quill.find(image)
        if (!blot || !this.quill) continue

        const index = this.quill.getIndex(blot)
        this.quill.deleteText(index, 1, "silent")
        this.quill.insertEmbed(index, "image", url, "user")
      }
    } finally {
      this.uploadingInline = false
    }
  }

  dataUrlToBlob(dataUrl) {
    const match = /^data:(image\/[\w.+-]+);base64,(.+)$/i.exec(dataUrl || "")
    if (!match) return null
    try {
      const bytes = Uint8Array.from(atob(match[2]), (char) => char.charCodeAt(0))
      return new Blob([bytes], { type: match[1].toLowerCase() })
    } catch (_error) {
      return null
    }
  }

  message(key) {
    const locale = document.documentElement.lang === "en" ? "en" : "pt-BR"
    return MESSAGES[locale][key]
  }

  async pickExistingImage(researchProjectId) {
    const response = await fetch(`/research_projects/${researchProjectId}/images`, {
      headers: { Accept: "application/json" },
      credentials: "same-origin"
    })

    if (!response.ok) return

    const data = await response.json()

    if (!data.images.length) {
      window.alert("Nenhuma imagem enviada ainda para este projeto. Envie uma pelo botão de imagem para poder reutilizá-la depois.")
      return
    }

    const range = this.quill.getSelection(true)
    this.openImageLibraryModal(data.images, (url) => {
      this.quill.insertEmbed(range.index, "image", url, "user")
      this.quill.setSelection(range.index + 1)
    })
  }

  openImageLibraryModal(images, onPick) {
    const modalElement = document.createElement("div")
    modalElement.className = "modal fade"
    modalElement.tabIndex = -1
    modalElement.innerHTML = `
      <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
          <div class="modal-header">
            <h5 class="modal-title">Escolher imagem do projeto</h5>
            <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
          </div>
          <div class="modal-body">
            <select class="form-select">
              ${images.map((image) => `<option value="${image.url}">${image.name}</option>`).join("")}
            </select>
          </div>
          <div class="modal-footer">
            <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Cancelar</button>
            <button type="button" class="btn btn-primary" data-action="insert">Inserir</button>
          </div>
        </div>
      </div>
    `
    document.body.appendChild(modalElement)

    const bsModal = new window.bootstrap.Modal(modalElement)
    modalElement.querySelector('[data-action="insert"]').addEventListener("click", () => {
      onPick(modalElement.querySelector("select").value)
      bsModal.hide()
    })
    modalElement.addEventListener("hidden.bs.modal", () => modalElement.remove())
    bsModal.show()
  }

  csrfToken() {
    return document.querySelector('meta[name="csrf-token"]')?.content
  }
}
