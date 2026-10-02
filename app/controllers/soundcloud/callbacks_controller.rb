# Where SoundCloud sends the owner back to, in the tab the connect opened. The consent is
# settled here, and the page left in the tab tells the app's own tab how it went.
class Soundcloud::CallbacksController < ApplicationController
  include SoundcloudEndpoint

  layout false

  rescue_from(Soundcloud::Error) { failed "SoundCloud did not complete the sign-in, so no account was connected." }

  def show
    # Taken out before anything else: whatever this answer comes to, the connect gets no other.
    state, verifier = session.delete(:soundcloud_state), session.delete(:soundcloud_verifier)

    if params[:error].present?
      failed "The connection was declined on SoundCloud, so no account was connected."
    elsif state.blank? || !ActiveSupport::SecurityUtils.secure_compare(state, params[:state].to_s)
      failed "This approval was already used, or it was not asked for from this browser."
    else
      connected SoundcloudConnection.establish(user: Current.user, code: params[:code].to_s, verifier: verifier, redirect_uri: redirect_uri)
    end
  end

  private
    def opened_in_a_tab?
      true
    end

    def connected(connection)
      whose = " as #{connection.username}" if connection.username.present?
      render :show, locals: { outcome: "connected", sentence: "Connected to SoundCloud#{whose}." }
    end

    def failed(sentence)
      render :show, status: :unprocessable_entity, locals: { outcome: "failed", sentence: sentence }
    end
end
