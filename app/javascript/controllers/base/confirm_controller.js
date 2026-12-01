import ApplicationController from "controllers/application_controller"

// SweetAlert2 confirm before a form submits (instead of data-turbo-confirm). Mount on the <form>:
//   form: { data: { controller: "base--confirm", action: "submit->base--confirm#submit",
//                   "base--confirm-title-value": "…", "base--confirm-text-value": "…",
//                   "base--confirm-confirm-text-value": "Delete", "base--confirm-intent-value": "danger" } }
//
// Values: title, text, confirmText (default "Confirm"), intent ("primary" or "danger"),
// icon (question | warning | error, default question).
export default class extends ApplicationController {
  static values = {
    title:       String,
    text:        String,
    confirmText: { type: String, default: "Confirm" },
    intent:      { type: String, default: "primary" },
    icon:        { type: String, default: "question" },
  }

  #confirmed = false

  connect() {
    this.#confirmed = false
  }

  async submit(event) {
    if (this.#confirmed) return

    event.preventDefault()

    const isConfirmed = await this.confirm({
      title:       this.titleValue,
      text:        this.textValue,
      icon:        this.iconValue,
      confirmText: this.confirmTextValue,
      intent:      this.intentValue,
    })

    if (isConfirmed) {
      // requestSubmit re-fires submit synchronously; the flag lets it through, then re-arms, since a page that
      // answers with a Turbo Stream doesn't reload and the next click must ask again.
      this.#confirmed = true
      this.element.requestSubmit()
      this.#confirmed = false
    }
  }
}
