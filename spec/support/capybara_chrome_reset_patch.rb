# frozen_string_literal: true

require "capybara/selenium/driver"

# Capybara 3.40.0 resets Chrome between examples with
# `Storage.clearDataForOrigin(origin: "*")`, which Chrome 158 rejects ("* is not a valid URL"),
# so every system spec errors (teamcapybara/capybara#2865). This swaps that one call for a
# browser-wide cookie clear plus a storage clear for the app server's own origin.
# It only acts on the "*" call, so it does nothing once a Capybara release stops making it;
# delete it then.
module CapybaraChromeResetPatch
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    super("Network.clearBrowserCookies")
    origin = Capybara.app_host || Capybara.current_session.server&.base_url
    super(cmd, params.merge(origin:)) if origin
  end
end

Capybara::Selenium::Driver::ChromeDriver.prepend(CapybaraChromeResetPatch)
