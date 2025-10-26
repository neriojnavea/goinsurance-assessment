import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="premium"
export default class extends Controller {
  static targets = ["loading"]
  static values = { uuid: String }

  connect() {
    this.element.addEventListener("turbo:before-fetch-request", this.showLoading.bind(this))
    this.element.addEventListener("turbo:frame-load", this.hideLoading.bind(this))
  }

  disconnect() {
    this.element.removeEventListener("turbo:before-fetch-request", this.showLoading.bind(this))
    this.element.removeEventListener("turbo:frame-load", this.hideLoading.bind(this))
  }

  update(event) {
    this.element.requestSubmit()
  }

  showLoading() {
    if (this.hasLoadingTarget) {
      this.loadingTarget.classList.remove("hidden")
    }
    this.disableControls(true)
  }

  hideLoading() {
    if (this.hasLoadingTarget) {
      this.loadingTarget.classList.add("hidden")
    }
    this.disableControls(false)
  }

  disableControls(disabled) {
    const controls = this.element.querySelectorAll("select, input[type='checkbox']")
    controls.forEach(control => {
      control.disabled = disabled
    })
  }
}
