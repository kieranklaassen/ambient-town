# Where Every sends a member back to after "Sign in with Every" (Every::SignInsController).
# A yes lets the browser in, with an entry on the list as a member. Anything else is a
# sentence on the page the press came from.
class Every::CallbacksController < ApplicationController
  include EveryDoor

  DECLINED = "You declined at Every, so you were not let in."
  PRESS_AGAIN = "The sign-in with Every did not finish in this browser. Press Sign in with Every again."
  INCOMPLETE = "Every could not complete the sign-in, so you were not let in. Try again, or use a code."
  TOO_MANY = "Too many tries. Try again in a few minutes."

  stands_at_the_door
  before_action :take_out_what_the_press_kept
  # Each return that carries a code costs Every two calls, so they are counted.
  rate_limit to: 10, within: 3.minutes, with: -> { turn_away_at_button TOO_MANY }

  rescue_from(Every::Error) { turn_away_at_button INCOMPLETE }

  # The access token is used for the one call that names the member, and is not kept.
  def show
    if params[:error].present?
      turn_away_at_button DECLINED
    elsif @state.blank? || !ActiveSupport::SecurityUtils.secure_compare(@state, params[:state].to_s)
      # Every signs a member in with a link it mails. Opened in another browser, the return
      # arrives where nothing was kept: pressing again there finds the member signed in at Every.
      turn_away_at_button PRESS_AGAIN
    else
      address = Every::Client.new.address_for(code: params[:code].to_s, verifier: @verifier, redirect_uri: every_callback_url)
      let_in(address, "member") || turn_away_at_button(INCOMPLETE)
    end
  end

  private
    # Taken out before anything else: whatever this return comes to, the press gets no other.
    def take_out_what_the_press_kept
      @state, @verifier, @from = session.delete(:every_state), session.delete(:every_verifier), session.delete(:every_from)
    end

    # To the page the press came from, or to the landing page when the session names none.
    def turn_away_at_button(sentence)
      turn_away sentence, by: :every, on_landing_page: @from != CODE_PAGE
    end
end
