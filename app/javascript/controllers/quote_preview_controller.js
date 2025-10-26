import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]
  static values = {
    url: String,
    debounceDelay: { type: Number, default: 300 }
  }
  
  connect() {
    this.debounceTimer = null
    this.isUpdating = false
    
    this.formTarget.addEventListener("change", this.handleChange.bind(this))
    this.formTarget.addEventListener("input", this.handleChange.bind(this))
  }
  
  disconnect() {
    if (this.debounceTimer) {
      clearTimeout(this.debounceTimer)
    }
    this.formTarget.removeEventListener("change", this.handleChange.bind(this))
    this.formTarget.removeEventListener("input", this.handleChange.bind(this))
  }
  
  handleChange(event) {
    if (this.debounceTimer) {
      clearTimeout(this.debounceTimer)
    }
    
    this.debounceTimer = setTimeout(() => {
      this.updatePreview()
    }, this.debounceDelayValue)
  }
  
  updatePreview() {
    console.log('updatePreview')
    console.log('this.isUpdating', this.isUpdating)
    if (this.isUpdating) {
      return
    }
    
    this.isUpdating = true
    
    const form = this.formTarget
    console.log('form', form)
    if (!form) {
      this.isUpdating = false
      return
    }
    
    const formData = new FormData(form)
    
    fetch(this.urlValue, {
      method: "POST",
      body: formData,
      headers: {
        "Accept": "text/html",
        "X-CSRF-Token": document.querySelector("[name='csrf-token']").content
      }
    })
    .then(response => {
      if (!response.ok) {
        throw new Error("Preview request failed")
      }
      return response.text()
    })
    .then(html => {
      const frame = document.getElementById("premium-preview")
      if (frame) {
        frame.innerHTML = html
      }
      this.isUpdating = false
    })
    .catch(error => {
      console.error("Preview update error:", error)
      this.isUpdating = false
    })
  }
}
