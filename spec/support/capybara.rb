# frozen_string_literal: true

require "capybara/rspec"
require "selenium-webdriver"

# System specs run on rack_test; tag one `:js` to run it in headless Chrome (Selenium Manager fetches a matching
# chromedriver), and `:js, :mobile` to run it at phone size. Failure screenshots go to tmp/capybara, which CI uploads.
CHROME_WINDOW_SIZE = "1400,1000"
CHROME_MOBILE_WINDOW_SIZE = "390,844"

# Chrome's password manager / breach-detection bubble lives outside the page, survives Capybara's
# per-example reset, and can steal focus from the next example's form after a sign-in with a
# well-known test password ("Password123!"). Turn it off for the test browser.
HEADLESS_CHROME_OPTIONS = lambda do |window_size|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument("--headless=new")
  options.add_argument("--no-sandbox")
  options.add_argument("--disable-dev-shm-usage")
  options.add_argument("--disable-gpu")
  options.add_argument("--disable-search-engine-choice-screen")
  options.add_argument("--window-size=#{window_size}")
  options.add_preference("credentials_enable_service", false)
  options.add_preference("profile.password_manager_enabled", false)
  options.add_preference("profile.password_manager_leak_detection", false)
  options
end

Capybara.register_driver :headless_chrome do |app|
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: HEADLESS_CHROME_OPTIONS.call(CHROME_WINDOW_SIZE))
end

# Its own named driver, so the phone size never leaks into desktop specs that share the browser session.
Capybara.register_driver :headless_chrome_mobile do |app|
  Capybara::Selenium::Driver.new(app, browser: :chrome, options: HEADLESS_CHROME_OPTIONS.call(CHROME_MOBILE_WINDOW_SIZE))
end

Capybara.javascript_driver     = :headless_chrome
Capybara.default_max_wait_time = 5
Capybara.server                = :puma, { Silent: true }
Capybara.server_host           = "127.0.0.1"
Capybara.save_path             = Rails.root.join("tmp/capybara")
Capybara.enable_aria_label     = true

module SystemSpecHelpers
  # Waits until a Stimulus controller is connected to the given element.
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

  # Retries the block (within Capybara's wait time) until it returns something
  # truthy, and returns that; fails with `message` otherwise — for browser- or
  # DB-side conditions no Capybara matcher expresses.
  def wait_until(message = "condition never held")
    page.document.synchronize { yield || raise(Capybara::ExpectationNotMet, message) }
  end

  # Emulates a browser time zone for the rest of the example. The override lives on
  # the shared Chrome session, which Capybara's reset doesn't touch, so the after
  # hook below restores the host zone before the next spec.
  def use_browser_time_zone(zone)
    page.driver.browser.execute_cdp("Emulation.setTimezoneOverride", timezoneId: zone)
    @browser_time_zone_overridden = true
  end
end

RSpec.configure do |config|
  config.include SystemSpecHelpers, type: :system

  config.before(:each, type: :system)               { driven_by :rack_test }
  config.before(:each, :js, type: :system)          { driven_by :headless_chrome }
  config.before(:each, :js, :mobile, type: :system) { driven_by :headless_chrome_mobile }

  config.after(:each, :js, type: :system) do
    page.driver.browser.execute_cdp("Emulation.setTimezoneOverride", timezoneId: "") if @browser_time_zone_overridden
  end
end
