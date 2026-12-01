# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Users", type: :request do
  let(:user) { create(:user) }

  describe "PATCH /users/theme" do
    it "redirects to sign in when not signed in" do
      patch user_theme_path, params: { theme: "slate" }

      expect(response).to redirect_to(new_user_session_path)
    end

    context "when signed in" do
      before { sign_in user }

      it "saves every palette in the theme enum" do
        User.themes.each_key do |theme|
          patch user_theme_path, params: { theme: theme }, as: :json

          expect(response).to have_http_status(:ok)
          expect(user.reload.theme).to eq(theme)
        end
      end

      it "falls back to light for an unknown theme" do
        user.update!(theme: "slate")

        patch user_theme_path, params: { theme: "dark" }, as: :json

        expect(user.reload.theme).to eq("light")
      end
    end
  end

  describe "the layout" do
    it "puts the user's palette on <html>" do
      user.update!(theme: "zinc")
      sign_in user

      get root_path

      expect(response.body).to include('<html data-theme="zinc">')
    end

    it "uses the light palette for visitors" do
      get new_user_session_path

      expect(response.body).to include('<html data-theme="light">')
    end
  end
end
