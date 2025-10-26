import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container", "template", "addButton"]
  static values = { 
    count: { type: Number, default: 1 }, 
    max: { type: Number, default: 8 } 
  }

  add() {
    if (this.countValue >= this.maxValue) {
      return
    }

    const template = this.templateTarget.content.cloneNode(true)
    const fieldset = template.querySelector('[data-traveler-target="fieldset"]')
    
    const newIndex = this.countValue
    this.updateFieldIndices(fieldset, newIndex)
    
    const heading = fieldset.querySelector('h3')
    if (heading) {
      heading.textContent = `Traveler ${newIndex + 1}`
    }
    
    this.containerTarget.appendChild(fieldset)
    
    this.countValue++
    this.updateAddButtonState()
  }

  remove(event) {
    const fieldset = event.target.closest('[data-traveler-target="fieldset"]')
    
    if (fieldset) {
      fieldset.remove()
      this.countValue--
      this.updateAddButtonState()
      this.renumberTravelers()
    }
  }

  updateFieldIndices(fieldset, index) {
    const inputs = fieldset.querySelectorAll('input, select, textarea')
    
    inputs.forEach(input => {
      if (input.name) {
        input.name = input.name.replace(/\[TEMPLATE_INDEX\]/, `[${index}]`)
      }
      if (input.id) {
        input.id = input.id.replace(/_TEMPLATE_INDEX_/, `_${index}_`)
      }
    })
  }

  renumberTravelers() {
    const fieldsets = this.containerTarget.querySelectorAll('[data-traveler-target="fieldset"]')
    
    fieldsets.forEach((fieldset, index) => {
      if (index === 0) return
      
      const heading = fieldset.querySelector('h3')
      if (heading) {
        heading.textContent = `Traveler ${index + 1}`
      }
      
      this.updateFieldIndices(fieldset, index)
    })
  }

  updateAddButtonState() {
    if (this.hasAddButtonTarget) {
      this.addButtonTarget.disabled = this.countValue >= this.maxValue
      
      if (this.countValue >= this.maxValue) {
        this.addButtonTarget.classList.add('opacity-50', 'cursor-not-allowed')
      } else {
        this.addButtonTarget.classList.remove('opacity-50', 'cursor-not-allowed')
      }
    }
  }
}
