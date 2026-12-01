import ApplicationController from "controllers/application_controller"

// Closes any open <details> menu in the header when a click lands outside it — wired via
// click@document->base--nav-dropdown#closeOutside on the header. Each <details> also has name="nav-menu", so the
// browser keeps only one open at a time.
export default class extends ApplicationController {
  static targets = ["menu"]

  closeOutside(event) {
    this.menuTargets.forEach((details) => {
      if (details.open && !details.contains(event.target)) details.open = false
    })
  }
}
