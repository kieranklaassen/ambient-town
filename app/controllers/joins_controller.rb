# The page an invitation's address opens, and the account it makes (AccountInvitation). The
# address ends in the invitation's token after a #, which no browser sends: the page reads it
# there and posts it, first to ask who the invitation is for, then with a name and a password
# to accept it. All of it is in front of early access and the sign-in, since the person
# invited has neither yet. Nothing here says why an invitation is dead, or that one ever was.
class JoinsController < ApplicationController
  DEAD = "This invitation is no longer good. Ask whoever sent it for another. If you have an account already, sign in."
  TOO_MANY = "Too many attempts. Try again later."

  allow_without_early_access
  allow_unauthenticated_access
  wrap_parameters false
  # Setting a cookie is what another site would forge a request for, so neither of these skips
  # the forgery check. They are counted apart: looking is one request for each time the address
  # is opened, and each acceptance of a live invitation hashes a password.
  rate_limit to: 10, within: 3.minutes, only: :lookup, name: "lookup", with: -> { render json: { error: TOO_MANY }, status: :too_many_requests }
  rate_limit to: 10, within: 3.minutes, only: :create, name: "accept", with: -> { refuse password: TOO_MANY }

  # A site that is its owner's alone accepts no invitation, and the page says so without asking.
  def show
    render inertia: "auth/join", props: { closed: (DEAD if owner_only?) }
  end

  # Who a live invitation is for. Looking uses nothing up.
  def lookup
    if invitation = live_invitation
      render json: { email_address: invitation.email_address, signed_in_as_other: find_session_by_cookie.present? }
    else
      render json: { error: DEAD }, status: :not_found
    end
  end

  # A refused name or password leaves the invitation to be accepted, so the page asks again.
  def create
    user = live_invitation&.accept(**given)

    if user.nil?
      refuse token: DEAD
    elsif user.persisted?
      sign_in user
      open_the_instrument
    else
      refuse user.errors.to_hash.transform_values(&:first)
    end
  end

  private
    # The address is sent to people, and what makes the preview of a link reads it as a browser
    # of ten years ago (WelcomesController). The page is words and a form, and all of them get it.
    def for_any_browser?
      action_name == "show"
    end

    def live_invitation
      AccountInvitation.live(params[:token]) unless owner_only?
    end

    # The name and the password as text. Anything else is one left out, which is refused in
    # the words for it.
    def given
      params.permit(:name, :password).with_defaults(name: "", password: "").to_h.symbolize_keys
        .transform_values { |value| value.is_a?(String) ? value : "" }
    end

    # Only once the account is there. The browser changes person: whoever was signed in here is
    # signed out, and nothing its Rails session held, the forgery token included, carries over.
    def sign_in(user)
      find_session_by_cookie&.destroy
      reset_session
      start_new_session_for user
      grant_early_access if EarlyAccess.required?
    end

    # The page is sent to load the instrument afresh, not to swap it in: the forgery token in
    # its head went with the Rails session, and the instrument would send it with every fetch.
    def open_the_instrument
      request.inertia? ? inertia_location(root_url) : redirect_to(root_url)
    end

    def refuse(errors)
      redirect_to join_path, inertia: { errors: errors }
    end
end
