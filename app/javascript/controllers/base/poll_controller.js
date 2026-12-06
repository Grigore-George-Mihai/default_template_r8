import ApplicationController from "controllers/application_controller"

// Reloads the host turbo-frame on a fixed interval. Mounted on a
// <turbo-frame src="…"> so each tick re-fetches fresh server-rendered content.
// Skips the reload while the tab is hidden — a backgrounded tab needn't poll.
export default class extends ApplicationController {
  static values = { interval: { type: Number, default: 5000 } }

  #timer = null

  connect() {
    this.#timer = setInterval(() => {
      if (!document.hidden) this.element.reload()
    }, this.intervalValue)
  }

  disconnect() {
    clearInterval(this.#timer)
  }
}
