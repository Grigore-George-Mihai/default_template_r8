import ApplicationController from "controllers/application_controller"

// Generic confirm dialog for form submissions.
// Mount on the <form> element (use button_to's form: option).
//
// Values:
//   title        - Dialog heading
//   text         - Subtext below the heading
//   confirmText  - Confirm button label (default: "Confirm")
//   intent       - "primary" (default) or "danger" — resolves the confirm
//                  button color from CSS vars (--color-slate-700 / --color-red-600)
//                  so it tracks themes. Pass "danger" for destructive actions.
//   confirmColor - Explicit hex override; takes precedence over intent.
//   icon         - SweetAlert icon: question | warning | error (default: question)

export default class extends ApplicationController {
  static values = {
    title:        String,
    text:         String,
    confirmText:  { type: String, default: "Confirm" },
    intent:       { type: String, default: "primary" },
    confirmColor: String,
    icon:         { type: String, default: "question" },
  }

  #confirmed = false

  connect() {
    // Reconnect-safety re-init (js-idioms lifecycle hygiene): today the flag
    // is only ever true inside the synchronous requestSubmit() window, but
    // this shared controller must not depend on that staying true.
    this.#confirmed = false
  }

  async submit(event) {
    if (this.#confirmed) return

    event.preventDefault()

    const isConfirmed = await this.confirm({
      title:        this.titleValue,
      text:         this.textValue,
      icon:         this.iconValue,
      confirmText:  this.confirmTextValue,
      intent:       this.intentValue,
      confirmColor: this.confirmColorValue,
    })

    if (isConfirmed) {
      // requestSubmit re-fires the submit event synchronously; the flag lets it
      // through, then re-arms — pages using enqueued_response never reload, so a
      // sticky flag would make every later click submit with no dialog.
      this.#confirmed = true
      this.element.requestSubmit()
      this.#confirmed = false
    }
  }
}
