# Stands in front of every page while EARLY_ACCESS_PASSWORD is set: a browser
# that has not given the password is sent to the page that asks for it. One
# that is signed in is not asked.
module EarlyAccessGate
  extend ActiveSupport::Concern

  LOCKED = "Ambient Town is in early access. Reload the page and enter the password, or sign in at /session/new."

  # What the landing page's forms say with a post, so what the server says of it comes back
  # to them there and not to the page that asks for the password alone.
  LANDING_PAGE = "welcome"

  included do
    before_action :require_early_access
  end

  class_methods do
    def allow_without_early_access(**options)
      skip_before_action :require_early_access, **options
    end
  end

  private
    def require_early_access
      return if early_access?

      device_token? ? request_device_sign_in : request_early_access
    end

    # The desktop app has no page to give the password on. It signs in to an
    # account instead (DevicesController), which says more than the password
    # does, and so does a browser that is signed in.
    def early_access?
      !EarlyAccess.required? || EarlyAccess.pass?(cookies.signed[:early_access]) || find_session_by_token.present? || signed_in_browser?
    end

    # A site that is its owner's alone keeps the password in front of the
    # sign-in, so there a browser gives it whoever it is signed in as.
    def signed_in_browser?
      !owner_only? && find_session_by_cookie.present?
    end

    # A page goes to the one that asks for the password. A fetch has no use for
    # that redirect and is told in words the page can show.
    def request_early_access
      respond_to do |format|
        format.html do
          session[:return_to_after_early_access] = after_early_access_url if request.get? || request.head?
          redirect_to new_early_access_path
        end
        format.any { render json: { error: LOCKED }, status: :forbidden }
      end
    end

    # Where a visitor who was asked for the password here goes once they have
    # given it: the instrument, unless the controller names a page of its own.
    # The last page asked for decides, so one that names none forgets the rest.
    def after_early_access_url
    end

    def device_token?
      ActionController::HttpAuthentication::Token.token_and_options(request).present?
    end

    # A device signs in instead of giving the password, so one whose token has
    # ended is told what a signed-out device is told anywhere else. It has no
    # page to give the password on: the app signs its person out and they sign
    # in again.
    def request_device_sign_in
      render json: { error: AccountEndpoint::SIGN_IN }, status: :unauthorized
    end

    def grant_early_access
      cookies.signed.permanent[:early_access] = { value: EarlyAccess.pass, httponly: true, same_site: :lax }
    end

    # Lets the browser in, and sends it to the page it was asked for the password at, or to
    # the instrument.
    def let_in_and_send_on
      grant_early_access
      redirect_to session.delete(:return_to_after_early_access) || root_url
    end

    # The forms that let a browser in carry no token: the landing page sends no cookie to
    # keep one by. So they are taken from this site's own pages. A browser says where a form
    # was sent from, and one that says nothing is taken at its word, as Rails takes it where
    # it asks for a token.
    def require_this_site
      head :forbidden unless request.origin.nil? || request.origin == request.base_url
    end

    def from_landing_page?
      params[:from] == LANDING_PAGE
    end
end
