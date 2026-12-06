# frozen_string_literal: true

require "rails_helper"

# Guards spec/support/capybara_chrome_reset_fix.rb: Capybara's session reset
# must still wipe cookies and local storage between examples on Chrome 158+.
RSpec.describe "Capybara session reset", :js, type: :system do
  it "clears local storage and cookies" do
    visit new_user_session_path
    page.execute_script('localStorage.setItem("reset_probe", "1"); document.cookie = "reset_probe=1; path=/"')

    Capybara.reset_sessions!
    visit new_user_session_path

    expect(page.evaluate_script('localStorage.getItem("reset_probe")')).to be_nil
    expect(page.evaluate_script("document.cookie")).not_to include("reset_probe")
  end
end
