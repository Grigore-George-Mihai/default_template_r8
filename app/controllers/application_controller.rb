# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include ErrorHandler
  include Pagy::Method

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?
  around_action :use_user_time_zone, if: :user_signed_in?

  allow_browser versions: :modern
  stale_when_importmap_changes

  add_flash_types :primary, :secondary, :success, :error, :warning, :danger, :info

  helper_method :toast_stream

  # For actions that start a Sidekiq job: answer with a toast (plus any streams the block returns) instead of a
  # redirect, so the page and its turbo_stream_from subscriptions stay alive for the job's broadcasts. A redirect would
  # reload the page and could miss them. HTML (non-Turbo clients) still redirects to `fallback`.
  def enqueued_response(message, fallback:, type: :info)
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: [toast_stream(message: message, type: type), *Array.wrap((yield if block_given?))]
      end
      format.html { redirect_to fallback, type => message }
    end
  end

  def toast_stream(message:, type:)
    turbo_stream.append("toasts", partial: "shared/toast", locals: { message: message, type: type })
  end

  private

  def use_user_time_zone(&)
    Time.use_zone(current_user.local_time_zone, &)
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[first_name last_name])
    devise_parameter_sanitizer.permit(:account_update, keys: %i[first_name last_name time_zone])
  end
end
