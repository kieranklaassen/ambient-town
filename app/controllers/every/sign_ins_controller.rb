# Sign in with Every, where the owner has set it up (Every.sign_in?): the press sends the
# browser to Every's own sign-in, and Every sends it back here signed in to an account of this
# site, the one made at that member's first sign-in or a new one (User.for_every). A member
# with no Every account makes one on Every's own pages and comes back the same way.
class Every::SignInsController < ApplicationController
  CALLED_OFF = "The sign-in with Every was called off, so you are not signed in."
  ANOTHER_BROWSER = "The sign-in with Every did not finish in this browser. Press Sign in with Every again."
  UNREACHABLE = "Every could not be reached just now, so you are not signed in. Try again in a moment."
  TAKEN = "An account here already has the address of your Every account. Sign in with that account's email and password."

  allow_unauthenticated_access
  # Signing in says more than the site's code does, as the sign-in with a password does.
  allow_without_early_access
  before_action -> { head :not_found unless Every.sign_in? }
  rate_limit to: 10, within: 3.minutes, only: :create, name: "press", with: -> { refuse SessionsController::TOO_MANY }
  rate_limit to: 10, within: 3.minutes, only: :callback, name: "return", with: -> { refuse SessionsController::TOO_MANY }

  # The session keeps a state to know Every's answer by and a verifier to prove who asked,
  # until the return takes them out again, and where to go back to once signed in.
  def create
    return redirect_to back_to if authenticated?

    session[:every_state] = SecureRandom.urlsafe_base64(32)
    session[:every_verifier] = SecureRandom.urlsafe_base64(64)
    session[:every_back_to] = back_to

    redirect_to Every::Client.new.authorize_url(redirect_uri: every_callback_url, state: session[:every_state], verifier: session[:every_verifier]),
      allow_other_host: true
  end

  def callback
    state, verifier, back = session.delete(:every_state), session.delete(:every_verifier), session.delete(:every_back_to)

    if params[:error].present?
      refuse CALLED_OFF
    elsif state.nil? || !ActiveSupport::SecurityUtils.secure_compare(state, params[:state].to_s) || params[:code].blank?
      refuse ANOTHER_BROWSER
    elsif (user = User.for_every(Every::Client.new.member_for(code: params[:code].to_s, verifier: verifier, redirect_uri: every_callback_url)))
      start_new_session_for user
      grant_early_access if EarlyAccess.required?
      redirect_to back || root_url
    else
      refuse TAKEN
    end
  rescue Every::Error
    refuse UNREACHABLE
  end

  private
    # A page of this site the press came from, by its path: the login page is no page to come
    # back to, so it is where the sign-in was going before it was asked for, or the instrument.
    def back_to
      path = params[:back].to_s
      if path.start_with?("/") && !path.start_with?("//") && !path.include?("\\") && !path.start_with?(new_session_path)
        path
      else
        session[:return_to_after_authenticating] || root_url
      end
    end

    def refuse(sentence)
      redirect_to new_session_path, inertia: { errors: { email_address: sentence } }
    end
end
