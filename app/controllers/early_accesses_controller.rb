class EarlyAccessesController < ApplicationController
  WRONG = "That is not the password."
  TOO_MANY = "Too many attempts. Try again later."

  allow_without_early_access
  allow_unauthenticated_access
  # The landing page asks for it too, and that page sends no cookie, so it has no token to
  # send with its form (WelcomesController). The password carries nobody's authority: there
  # is no account behind it for another site to borrow. So it is taken without a token, from
  # this site's own pages: another site's form would spend a visitor's tries for them, so
  # that is asked before a try is counted.
  skip_forgery_protection only: :create
  before_action :require_this_site, only: :create
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { refuse TOO_MANY }

  def new
    return redirect_to root_url if early_access?

    # Where the Every door is on, the page offers its two ways in under the password's.
    render inertia: "auth/early-access", props: { door: Every.door? }
  end

  def create
    if EarlyAccess.unlocked_by?(params[:password])
      let_in_and_send_on
    else
      refuse WRONG
    end
  end

  private
    # Back to where it was typed: the page that asks for it alone, or its field on the
    # landing page, which is the front door for a browser that has not been let in.
    def refuse(message)
      redirect_to from_landing_page? ? root_url(anchor: "code") : new_early_access_path,
        inertia: { errors: { password: message } }
    end
end
