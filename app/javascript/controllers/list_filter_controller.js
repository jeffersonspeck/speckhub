import { Controller } from "@hotwired/stimulus"

const plain = (text) => text.normalize("NFD").replace(/\p{Diacritic}/gu, "").toLowerCase()

// Narrows a list that is already on the page as the person types.
export default class extends Controller {
  static targets = ["item"]

  filter(event) {
    const query = plain(event.target.value.trim())
    this.itemTargets.forEach((item) => {
      // What is already checked stays in sight, as it will be submitted.
      item.hidden = !plain(item.textContent).includes(query) && !item.querySelector("input:checked")
    })
  }

  // Enter would submit the surrounding form.
  ignoreEnter(event) {
    if (event.key === "Enter") event.preventDefault()
  }
}
