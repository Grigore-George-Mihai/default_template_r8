import ApplicationController from "controllers/application_controller"

// Makes a field read-only while its form submits, so a second Enter or click can't send it twice.
export default class extends ApplicationController {
  #form    = null
  #onStart = null
  #onEnd   = null

  connect() {
    this.#form = this.element.closest("form")
    if (!this.#form) return

    this.#onStart = () => { this.element.readOnly = true }
    this.#onEnd   = () => { this.element.readOnly = false }
    this.#form.addEventListener("turbo:submit-start", this.#onStart)
    this.#form.addEventListener("turbo:submit-end",   this.#onEnd)
  }

  disconnect() {
    if (!this.#form) return
    this.#form.removeEventListener("turbo:submit-start", this.#onStart)
    this.#form.removeEventListener("turbo:submit-end",   this.#onEnd)
  }
}
