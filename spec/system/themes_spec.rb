# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Themes", :js, type: :system do
  def select_theme(theme)
    find("button[data-base--theme-theme-param='#{theme}']").click
  end

  def sign_in_through_form(user)
    fill_in "Email", with: user.email
    fill_in "Password", with: user.password
    click_button "Sign In"
    expect(page).to have_css("summary", text: "Account")
  end

  describe "on the Profile page" do
    let(:user) { create(:user) }

    before do
      sign_in user
      visit edit_user_registration_path
      wait_for_stimulus_controller("[data-controller~='base--theme']", "base--theme")
    end

    it "applies the picked palette at once and saves it" do
      select_theme("slate")

      expect(page).to have_css('html[data-theme="slate"]')
      expect(page).to have_css("button[data-base--theme-theme-param='slate'][data-active='true']")
      expect(page).to have_text("Theme saved")
      expect(user.reload.theme).to eq("slate")
    end

    it "switches the page to the dark surface tokens" do
      light_background = computed_style("body", "backgroundColor")

      select_theme("zinc")

      expect(page).to have_css('html[data-theme="zinc"]')
      expect(computed_style("body", "backgroundColor")).not_to eq(light_background)
    end

    it "shows an error toast when saving fails" do
      page.execute_script('window.fetch = () => Promise.resolve(new Response("", { status: 500 }))')

      select_theme("zinc")

      expect(page).to have_text("Failed to save theme preference.")
    end
  end

  # Turbo copies only lang/dir onto <html> when it swaps a page; application.js carries data-theme over.
  describe "across sign in and sign out" do
    let(:user) { create(:user, theme: "stone") }

    it "applies the user's palette right after signing in through Turbo" do
      visit new_user_session_path
      expect(page).to have_css('html[data-theme="light"]')

      sign_in_through_form(user)

      expect(page).to have_css('html[data-theme="stone"]')
    end

    it "drops back to light right after signing out through Turbo" do
      sign_in user
      visit root_path
      expect(page).to have_css('html[data-theme="stone"]')

      find("summary", text: "Account").click
      click_link "Sign out"

      expect(page).to have_css('html[data-theme="light"]')
    end
  end
end
