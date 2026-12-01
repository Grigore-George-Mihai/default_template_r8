import ApplicationController from "controllers/application_controller"

// A toast (shared/_toast): removes itself after a few seconds or on its close button.
export default class extends ApplicationController {
  #timer = null

  connect() {
    this.#timer = setTimeout(() => this.close(), 3000)
  }

  disconnect() {
    clearTimeout(this.#timer)
  }

  close() {
    this.element.remove()
  }
}
