import ApplicationController from "controllers/application_controller"

// The Profile page's palette swatches: applies the picked theme to <html> at once, then saves it (PATCH /users/theme).
export default class extends ApplicationController {
  static targets = ["swatch"]

  async select(event) {
    const theme = event.params.theme
    if (!theme) return

    document.documentElement.setAttribute("data-theme", theme)
    this.swatchTargets.forEach(el => {
      el.dataset.active = String(el === event.currentTarget)
    })

    const { ok } = await this.requestJson("/users/theme", { method: "PATCH", body: { theme } })
    if (ok) this.toast("Theme saved", "success")
    else this.toast("Failed to save theme preference.", "error")
  }
}
