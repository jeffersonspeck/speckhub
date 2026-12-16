import { Controller } from "@hotwired/stimulus"

const STEPS = [1, 1.125, 1.25, 1.375]
const STORAGE_KEY = "panelFontScale"

export default class extends Controller {
  connect() {
    this.applyScale(this.currentScale())
  }

  increase() {
    const currentIndex = STEPS.indexOf(this.currentScale())
    const nextScale = STEPS[(currentIndex + 1) % STEPS.length]
    localStorage.setItem(STORAGE_KEY, nextScale)
    this.applyScale(nextScale)
  }

  currentScale() {
    const stored = parseFloat(localStorage.getItem(STORAGE_KEY))
    return STEPS.includes(stored) ? stored : STEPS[0]
  }

  applyScale(scale) {
    document.documentElement.style.setProperty("--panel-font-scale", scale)
  }
}
