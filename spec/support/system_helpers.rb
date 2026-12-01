# frozen_string_literal: true

module SystemHelpers
  # Waits until a Stimulus controller is connected to the element (window.Stimulus, controllers/application.js), so a
  # click doesn't land before its action is wired.
  def wait_for_stimulus_controller(css, identifier)
    page.document.synchronize(Capybara.default_max_wait_time) do
      ready = page.evaluate_script(<<~JS)
        !!(window.Stimulus && window.Stimulus.getControllerForElementAndIdentifier(
          document.querySelector(#{css.to_json}), #{identifier.to_json}
        ))
      JS

      raise Capybara::ElementNotFound, "Stimulus controller '#{identifier}' not connected to '#{css}'" unless ready
    end
  end

  # The computed CSS `property` (camelCase) of the first element matching `selector`.
  def computed_style(selector, property)
    page.evaluate_script("getComputedStyle(document.querySelector(#{selector.to_json}))[#{property.to_json}]")
  end
end

RSpec.configure do |config|
  config.include SystemHelpers, type: :system
end
