import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "template", "position"]

  connect() {
    this.renumber()
  }

  add(event) {
    event.preventDefault()
    const key = `${Date.now()}${String(Math.floor(Math.random() * 1000)).padStart(3, "0")}`
    this.containerTarget.insertAdjacentHTML("beforeend", this.templateTarget.innerHTML.replaceAll("NEW_RECORD", key))
    this.renumber()
  }

  remove(event) {
    event.preventDefault()
    const row = event.target.closest("[data-nested-form-row]")
    const destroyField = row?.querySelector("input[data-destroy-field]")

    if (destroyField) {
      destroyField.value = "1"
      row.hidden = true
    } else {
      row?.remove()
    }
    this.renumber()
  }

  moveUp(event) {
    event.preventDefault()
    const row = event.target.closest("[data-nested-form-row]")
    const previous = this.adjacentVisibleRow(row, "previousElementSibling")
    if (previous) row.parentElement.insertBefore(row, previous)
    this.renumber()
  }

  moveDown(event) {
    event.preventDefault()
    const row = event.target.closest("[data-nested-form-row]")
    const next = this.adjacentVisibleRow(row, "nextElementSibling")
    if (next) row.parentElement.insertBefore(next, row)
    this.renumber()
  }

  adjacentVisibleRow(row, direction) {
    let sibling = row?.[direction]
    while (sibling && sibling.hidden) sibling = sibling[direction]
    return sibling
  }

  renumber() {
    this.positionTargets.forEach((field, index) => { field.value = index })
  }
}
