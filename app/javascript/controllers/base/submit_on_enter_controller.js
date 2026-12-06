import ApplicationController from "controllers/application_controller"

// Enter submits the enclosing form (a textarea's Shift+Enter still adds a newline), once per submission.
export default class extends ApplicationController {
  #form       = null
  #submitting = false
  #onStart    = null
  #onEnd      = null

  connect() {
    this.#form = this.element.closest("form")
    if (!this.#form) return

    this.#submitting = false
    this.#onStart = () => { this.#submitting = true }
    this.#onEnd   = () => { this.#submitting = false }
    this.#form.addEventListener("turbo:submit-start", this.#onStart)
    this.#form.addEventListener("turbo:submit-end",   this.#onEnd)
  }

  disconnect() {
    if (!this.#form) return
    this.#form.removeEventListener("turbo:submit-start", this.#onStart)
    this.#form.removeEventListener("turbo:submit-end",   this.#onEnd)
  }

  // Wired as `keydown.enter->…#maybeSubmit`: Stimulus's key filter only matches a
  // bare Enter, so any modifier (Shift/Ctrl/Cmd/Alt) + Enter falls through to the
  // browser's default (only Shift+Enter inserts a newline).
  maybeSubmit(event) {
    event.preventDefault()
    if (this.#submitting || !this.#form) return

    const submitter = this.#form.querySelector("button[type=submit], input[type=submit]")
    this.#form.requestSubmit(submitter)
  }
}
