import { Application } from "@hotwired/stimulus"

const application = Application.start()

application.debug = false
window.Stimulus   = application // system specs wait on it (wait_for_stimulus_controller)

export { application }
