import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox", "fields"]

  toggle() {
    if (this.checkboxTarget.checked) {
      this.fieldsTarget.classList.remove("hidden")
      this.enableFields()
    } else {
      this.fieldsTarget.classList.add("hidden")
      this.disableFields()
    }
  }

  enableFields() {
    const inputs = this.fieldsTarget.querySelectorAll('input')
    inputs.forEach(input => {
      input.disabled = false
    })
  }

  disableFields() {
    const inputs = this.fieldsTarget.querySelectorAll('input')
    inputs.forEach(input => {
      input.disabled = true
      input.value = ''
    })
  }
}
