# frozen_string_literal: true

# Chrome 158 rejects the "*" origin Capybara 3.40's ChromeDriver#reset! passes to
# Storage.clearDataForOrigin ("invalid argument: * is not a valid URL"), so every
# :js example fails in teardown. Upstream: teamcapybara/capybara#2865 (fix PRs
# #2867 / #2868, unmerged). Until a release lands, swap that one CDP call for
# what it did on Chrome <= 157: clear every cookie, plus local storage for each
# origin this tab visited. Older Chromes still take "*", so it's tried first.
#
# Delete this file once Gemfile.lock moves past capybara 3.40.0 — the guard below
# stops applying it then, so a fixed release isn't shadowed.
module CapybaraChromeResetFix
  private

  def execute_cdp(cmd, params = {})
    return super unless cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"

    begin
      super
    rescue Selenium::WebDriver::Error::InvalidArgumentError
      super("Network.clearBrowserCookies")
      return unless params[:storageTypes].to_s.include?("local_storage")

      visited_origins.each do |origin|
        super(cmd, { origin: origin, storageTypes: "local_storage" })
      end
    end
  end

  # reset! has already navigated to about:blank, but the tab's history still
  # holds the pages the example visited.
  def visited_origins
    execute_cdp("Page.getNavigationHistory")["entries"].filter_map do |entry|
      uri = URI.parse(entry["url"].to_s)
      "#{uri.scheme}://#{uri.authority}" if %w[http https].include?(uri.scheme)
    rescue URI::InvalidURIError
      nil
    end.uniq
  end
end

if Gem::Version.new(Capybara::VERSION) <= Gem::Version.new("3.40.0")
  require "capybara/selenium/driver"
  Capybara::Selenium::Driver::ChromeDriver.prepend(CapybaraChromeResetFix)
end
