# The list of those who asked for an account. Whoever reads the landing page leaves an
# address there; the owner reads them, and invites whom they choose (AccountInvitation).
class InviteRequestsController < ApplicationController
  THANKS = "You are on the list. We will write when there is a place for you."
  NOT_AN_ADDRESS = "That does not look like an email address."
  TOO_MANY = "Too many requests. Try again in a minute."

  allow_unauthenticated_access if: :asked_without_a_sign_in?
  # Asking carries nobody's authority: there is no account behind it for another site to
  # borrow. So the form also works posted as plain HTML, before the page's script has loaded.
  skip_forgery_protection only: :create
  before_action :require_owner, only: :index
  rate_limit to: 5, within: 1.minute, only: :create, with: -> { refuse TOO_MANY }

  # One address a line, oldest first, as text to copy.
  def index
    render plain: InviteRequest.oldest_first.map(&:to_s).join("\n")
  end

  def create
    invite_request = InviteRequest.ask(params.permit(:email_address)[:email_address])

    if invite_request.persisted?
      redirect_back_or_to welcome_url, notice: THANKS
    else
      refuse NOT_AN_ADDRESS
    end
  end

  private
    # The form is on a page any browser is given, so any browser may send it.
    def for_any_browser?
      action_name == "create"
    end

    # Asking takes no sign-in, except of a site that is the owner's alone.
    def asked_without_a_sign_in?
      action_name == "create" && !owner_only?
    end

    def require_owner
      head :not_found unless Current.user.owner?
    end

    def refuse(message)
      redirect_back_or_to welcome_url, inertia: { errors: { email_address: message } }
    end
end
