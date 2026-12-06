import ApplicationController from "controllers/application_controller"

export default class extends ApplicationController {
  static values = { name: String }

  connect() {
    document.dispatchEvent(new CustomEvent("job:event", { detail: { name: this.nameValue } }))
    this.element.remove()
  }
}
