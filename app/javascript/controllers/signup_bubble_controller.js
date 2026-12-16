import { Controller } from "@hotwired/stimulus"

// Floating "create your account" bubble for visitors. Closing it hides it until the browser tab
// is closed; it stays above the cookie banner while that one is on screen.
const STORAGE_KEY = "signupBubbleDismissed"

export default class extends Controller {
  connect() {
    if (sessionStorage.getItem(STORAGE_KEY)) return

    this.element.hidden = false
    this.banner = document.querySelector(".cookie-consent-banner")
    this.place = this.place.bind(this)
    if (this.banner) {
      this.observer = new MutationObserver(this.place)
      this.observer.observe(this.banner, { attributes: true, attributeFilter: ["hidden"] })
    }
    window.addEventListener("resize", this.place)
    requestAnimationFrame(this.place)
  }

  disconnect() {
    this.observer?.disconnect()
    window.removeEventListener("resize", this.place)
  }

  place() {
    const bannerHeight = this.banner && !this.banner.hidden ? this.banner.offsetHeight : 0
    this.element.style.bottom = `${bannerHeight + 20}px`
  }

  dismiss() {
    sessionStorage.setItem(STORAGE_KEY, "1")
    this.element.hidden = true
  }
}
