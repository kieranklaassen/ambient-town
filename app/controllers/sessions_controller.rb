class SessionsController < ApplicationController
  WRONG = "Try another email address or password."
  TOO_MANY = "Too many attempts. Try again later."

  allow_unauthenticated_access only: %i[ new create ]
  allow_without_early_access if: :open_to_anyone?
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { refuse TOO_MANY, :too_many_requests }

  def new
    return redirect_to root_url if auto_login?

    render inertia: "auth/login"
  end

  # The page signs in with a fetch, so what is playing carries on; the login
  # page posts its form.
  def create
    if user = User.authenticate_by(credentials)
      return refuse NO_OTHER_ACCOUNT, :forbidden if shut_out?(user)

      start_new_session_for user
      grant_early_access if EarlyAccess.required?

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
    # An account says more than the site's code does, so signing in asks for none. A site
    # that is its owner's alone keeps the code in front of this too.
    def open_to_anyone?
      action_name.in?(%w[ new create ]) && !owner_only?
    end

    def refuse(message, status)
      respond_to do |format|
        format.html { redirect_to new_session_path, inertia: { errors: { email_address: message } } }
        format.json { render json: { error: message }, status: status }
      end
    end
end
