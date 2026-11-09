class SessionsController < ApplicationController
  WRONG = "Try another email address or password."
  TOO_MANY = "Too many attempts. Try again later."

  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { refuse TOO_MANY, :too_many_requests }

  # The page's fetch is told in words it can show, as it is by everything else it asks
  # (AccountEndpoint). The login page's form is left the error page.
  rescue_from ActionController::InvalidAuthenticityToken do |error|
    raise error unless request.format.json?

    render json: { error: "This page is out of date. Reload it and try again." }, status: :unprocessable_entity
  end

  def new
    return redirect_to root_url if auto_login?

    render inertia: "auth/login", props: { everySignIn: Every.sign_in? }
  end

  # The page signs in with a fetch, so what is playing carries on; the login
  # page posts its form.
  def create
    if user = User.authenticate_by(credentials)
      return refuse NO_OTHER_ACCOUNT, :forbidden if shut_out?(user)

      start_new_session_for user

      respond_to do |format|
        format.html { redirect_to after_authentication_url }
        format.json { render json: { account: user.account }, status: :created }
      end
    else
      refuse WRONG, :unauthorized
    end
  end

  def destroy
    terminate_session

    respond_to do |format|
      format.html { redirect_to new_session_path, status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Only signing out needs a sign-in here. Where it has already ended (in another tab, by a
    # new password) the page's fetch is told it is signed out: led to the login page it sends
    # its DELETE on there, is told 404, and the page goes on showing the account.
    def request_authentication
      request.format.json? ? head(:no_content) : super
    end

    def refuse(message, status)
      respond_to do |format|
        format.html { redirect_to new_session_path, inertia: { errors: { email_address: message } } }
        format.json { render json: { error: message }, status: status }
      end
    end
end
