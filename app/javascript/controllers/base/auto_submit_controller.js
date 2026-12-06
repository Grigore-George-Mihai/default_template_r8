import ApplicationController from "controllers/application_controller"

// Submits the form when a field changes.
// Mount on the <form> with change->base--auto-submit#submit there (change bubbles), or on single fields.
export default class extends ApplicationController {
  submit() {
    this.element.requestSubmit()
  }
}
