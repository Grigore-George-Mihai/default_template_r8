import ApplicationController from "controllers/application_controller"

// Empties a field (e.g. a search or message input) after its form submits successfully.
export default class extends ApplicationController {
  #form  = null
  #onEnd = null

  connect() {
    this.#form = this.element.closest("form")
    if (!this.#form) return

    this.#onEnd = (event) => {
      if (event.detail?.success) this.element.value = ""
    }
    this.#form.addEventListener("turbo:submit-end", this.#onEnd)
  }

  disconnect() {
    if (!this.#form) return
    this.#form.removeEventListener("turbo:submit-end", this.#onEnd)
  }
}
