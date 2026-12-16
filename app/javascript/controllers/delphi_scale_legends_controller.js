import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["min", "max", "container"]
  static values = { legends: Object, fieldName: { type: String, default: "delphi_study[scale_legends]" } }

  connect() {
    this.rebuild()
  }

  rebuild() {
    const min = parseInt(this.minTarget.value, 10)
    const max = parseInt(this.maxTarget.value, 10)
    const current = this.currentValues()

    this.containerTarget.innerHTML = ""
    if (Number.isNaN(min) || Number.isNaN(max) || max <= min || max - min > 20) return

    for (let value = min; value <= max; value++) {
      const wrapper = document.createElement("div")
      wrapper.className = "col-md-3"

      const label = document.createElement("label")
      label.className = "form-label small mb-1"
      label.textContent = value
      label.setAttribute("for", `delphi_study_scale_legends_${value}`)

      const input = document.createElement("input")
      input.type = "text"
      input.className = "form-control form-control-sm"
      input.name = `${this.fieldNameValue}[${value}]`
      input.id = `delphi_study_scale_legends_${value}`
      input.maxLength = 120
      input.value = current[value] ?? this.legendsValue[value] ?? ""

      wrapper.append(label, input)
      this.containerTarget.appendChild(wrapper)
    }
  }

  currentValues() {
    const values = {}
    this.containerTarget.querySelectorAll("input").forEach((input) => {
      const match = input.name.match(/\[(-?\d+)\]$/)
      if (match) values[match[1]] = input.value
    })
    return values
  }
}
