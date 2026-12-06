# frozen_string_literal: true

class UsersController < ApplicationController
  # Saves the palette the Profile page's base--theme controller already applied. An unknown value falls back to light.
  def update_theme
    current_user.update!(theme: params[:theme].presence_in(User.themes.keys) || "light") # rubocop:disable Rails/StrongParametersExpect
    head :ok
  end
end
