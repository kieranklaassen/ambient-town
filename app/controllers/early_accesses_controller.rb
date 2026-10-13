class EarlyAccessesController < ApplicationController
  WRONG = "That is not the password."
  TOO_MANY = "Too many attempts. Try again later."

  # What the landing page's own field says with a password, so a wrong one comes back to it.
  LANDING_PAGE = "welcome"
  # What the tries made with an invite link's password are counted under.
  LINK = "link"

  allow_without_early_access
  allow_unauthenticated_access
  # The landing page asks for it too, and that page sends no cookie, so it has no token to
  # send with its form (WelcomesController). The password carries nobody's authority: there
  # is no account behind it for another site to borrow. So it is taken without a token, from
  # this site's own pages: another site's form would spend a visitor's tries for them, so
  # that is asked before a try is counted.
  skip_forgery_protection only: :create
  before_action :require_this_site, only: :create
  # An invite link carries the password after its #, and the page it opens sends it with no
  # press (app/frontend/lib/invite-link.ts). So another site can have a try made after all:
  # its link opens this site's own page. Those tries say what they are and are counted apart,
  # so that a link spends none of the tries a visitor types. Saying so buys ten more and no
  # way round the count.
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { refuse TOO_MANY },
    by: -> { from_link? ? "#{request.remote_ip}:#{LINK}" : request.remote_ip }

  def new
    return redirect_to root_url if early_access?

    render inertia: "auth/early-access"
  end

  def create
    if EarlyAccess.unlocked_by?(params[:password])
      grant_early_access
      redirect_to session.delete(:return_to_after_early_access) || root_url
    else
      refuse WRONG
    end
  end

  private
    # A browser says where a form was sent from. One that says nothing is taken at its word,
    # as Rails takes it where it asks for a token.
    def require_this_site
      head :forbidden unless request.origin.nil? || request.origin == request.base_url
    end

    # Back to where it was typed: the page that asks for it alone, or its field on the
    # landing page, which is the front door for a browser that has not been let in.
    def refuse(message)
      redirect_to asked_on_landing_page? ? root_url(anchor: "code") : new_early_access_path,
        inertia: { errors: { password: message } }
    end

    def asked_on_landing_page?
      params[:from] == LANDING_PAGE
    end

    def from_link?
      params[:link].present?
    end
end
