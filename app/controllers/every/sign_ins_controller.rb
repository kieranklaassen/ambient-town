# The press of "Sign in with Every": the way in for someone who has an Every account. A plain
# form posts here, from a page that may have sent no cookie until now, so this is where the
# session begins. The browser gets a redirect to Every's own sign-in, and Every sends it back
# to Every::CallbacksController.
class Every::SignInsController < ApplicationController
  include EveryDoor

  stands_at_the_door
  skip_forgery_protection
  before_action :require_this_site

  # The session keeps a state to know Every's answer by, a verifier to prove who asked, and
  # the page the press came from, until the return takes them out again. Every is asked
  # nothing yet, and no campaign tag goes with the visitor: Every records tags only at the
  # top of a public page's address.
  def create
    session[:every_state] = SecureRandom.urlsafe_base64(32)
    session[:every_verifier] = SecureRandom.urlsafe_base64(64)
    session[:every_from] = params[:from] == LANDING_PAGE ? LANDING_PAGE : "code"

    redirect_to authorize_url, allow_other_host: true, status: :see_other
  end

  private
    # Every's own sign-in, at the host the server is set to: nothing the browser sent is in it.
    def authorize_url
      Every::Client.new.authorize_url(redirect_uri: every_callback_url, state: session[:every_state],
        verifier: session[:every_verifier])
    end
end
