# The owner's connection to SoundCloud: what the panel shows of it, the start of connecting,
# and disconnecting.
class Soundcloud::ConnectionsController < ApplicationController
  include SoundcloudEndpoint

  # Asks SoundCloud nothing: the panel reads this often.
  def show
    render json: status_with(Current.user.soundcloud_connection)
  end

  # Reached by a form the page posts into a new tab, so that the page itself stays where it is
  # and what is playing carries on. The tab gets a redirect to SoundCloud, or a sentence.
  def create
    if !Soundcloud.configured?
      refuse Soundcloud.setup, :service_unavailable
    elsif request.base_url != redirect_origin
      refuse "SoundCloud sends you back to #{redirect_origin}, so connect from there.", :unprocessable_entity
    else
      redirect_to authorize_url, allow_other_host: true
    end
  end

  # The app forgets its tokens. SoundCloud is not told. An upload on its way still needs them.
  def destroy
    if SoundcloudUpload.active_for?(Current.user)
      render_error "An upload is running; disconnect when it ends.", :conflict
    else
      Current.user.soundcloud_connection&.destroy!
      render json: status_with(nil)
    end
  end

  private
    def opened_in_a_tab?
      action_name == "create"
    end

    # What the panel needs to know before it offers anything: whether the server can reach
    # SoundCloud at all, whose account is connected, whether a draft can be asked for, and
    # where the latest upload stands, so that a reloaded page or a second tab shows it too.
    def status_with(connection)
      { configured: Soundcloud.configured?, setup: Soundcloud.setup, redirect_uri: redirect_uri, draft: Agent.for(Current.user).available?,
        connection: connection&.summary, upload: SoundcloudUpload.latest_for(Current.user)&.summary }
    end

    # The session keeps a state to know SoundCloud's answer by and a verifier to prove who
    # asked, until the callback takes them out again.
    def authorize_url
      session[:soundcloud_state] = SecureRandom.urlsafe_base64(32)
      session[:soundcloud_verifier] = SecureRandom.urlsafe_base64(64)

      Soundcloud::Client.new.authorize_url(redirect_uri: redirect_uri, state: session[:soundcloud_state], verifier: session[:soundcloud_verifier])
    end

    # The session's cookie comes back only to the address it was set from, so a connect begun
    # anywhere else would not be known on its return.
    def redirect_origin
      URI.join(redirect_uri, "/").to_s.chomp("/")
    end

    def refuse(sentence, status)
      render "soundcloud/callbacks/show", layout: false, status: status, locals: { outcome: "failed", sentence: sentence }
    end
end
