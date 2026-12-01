# frozen_string_literal: true

# Turns the errors a request can hit into a message the user sees: a toast for Turbo submissions, a
# redirect with an alert for HTML, JSON for JSON.
module ErrorHandler
  extend ActiveSupport::Concern

  included do
    rescue_from ActiveRecord::RecordNotFound do |e|
      respond_with_error(ErrorMessages.not_found(e), :not_found)
    end

    rescue_from ActiveRecord::RecordInvalid do |e|
      respond_with_error(e.message, :unprocessable_content)
    end

    rescue_from ActionController::ParameterMissing do |e|
      respond_with_error(e.message, :unprocessable_content)
    end
  end

  private

  # Turbo submissions get the error as a toast in place: a redirect would be followed inside a <turbo-frame>, whose
  # frame layout has no #toasts, so the flash would be dropped there and leak onto the next full page instead.
  def respond_with_error(message, status)
    respond_to do |format|
      format.turbo_stream { render turbo_stream: toast_stream(message: message, type: :error), status: status }
      format.json { render json: { errors: message }, status: status }
      format.html { redirect_back_or_to root_path, alert: message, status: :see_other }
    end
  end
end
