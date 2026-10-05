# The desktop app signing in to the account. It is not a page of this site:
# it has no cookie and no forgery token to send, so it signs in here with the
# same email address and password and is handed a token, which it sends with
# every request from then on (Authentication#find_session_by_token). A device
# is a Session like a browser's, and signing out ends it the same way.
class DevicesController < ApplicationController
  include AccountEndpoint

  allow_unauthenticated_access only: :create
  # The app cannot give the early-access password, and has no need to: what it gives here is the owner's own.
  allow_without_early_access only: :create
  # Nothing to forge: signing in sets no cookie here, and the token goes to whoever asked.
  skip_forgery_protection only: :create
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { render_error SessionsController::TOO_MANY, :too_many_requests }

  # Who the device is signed in as: how it finds out that its token still stands.
  def show
    render json: { account: Current.user.account }
  end

  def create
    if user = User.authenticate_by(credentials)
      return render_error NO_OTHER_ACCOUNT, :forbidden if shut_out?(user)

      device = user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip)
      render json: { account: user.account, token: device.device_token }, status: :created
    else
      render_error SessionsController::WRONG, :unauthorized
    end
  end

  def destroy
    Current.session.destroy
    head :no_content
  end
end
