# What the page asks for with `fetch` on the signed-in owner's behalf: answers
# are JSON, and a refusal says why in words the page can show, where a
# redirect to the login page would be of no use.
module AccountEndpoint
  extend ActiveSupport::Concern

  SIGN_IN = "Sign in to save sessions and open them again."

  included do
    rescue_from(ActionController::InvalidAuthenticityToken) { render_error "This page is out of date. Reload it and try again.", :unprocessable_entity }
  end

  private
    def request_authentication
      render_error SIGN_IN, :unauthorized
    end

    def render_error(message, status)
      render json: { error: message }, status: status
    end
end
