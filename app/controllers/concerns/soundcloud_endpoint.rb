# What every SoundCloud controller shares. The page asks them with `fetch`, so a refusal is
# JSON with a sentence the page can show, as AccountEndpoint's are.
module SoundcloudEndpoint
  extend ActiveSupport::Concern

  included do
    # Auto-login signs every visitor in as the owner, a tunnel's visitors included. Their
    # requests arrive from 127.0.0.1 as the owner's own do, and only the host tells them apart.
    prepend_before_action :refuse_other_hosts, if: :auto_login?

    rescue_from(ActionController::InvalidAuthenticityToken) { render_error "This page is out of date. Reload it and try again.", :unprocessable_entity }
  end

  private
    def refuse_other_hosts
      render_error "While auto-login is on, SoundCloud is only available at localhost.", :forbidden unless request.host == "localhost"
    end

    # A fetch has no use for the redirect to the login page. What opens in a tab of its own does.
    def request_authentication
      opened_in_a_tab? ? super : render_error("Sign in to upload to SoundCloud.", :unauthorized)
    end

    # Connecting happens in a new tab: the form that starts it and the page SoundCloud sends
    # the owner back to. Those say so here.
    def opened_in_a_tab?
      false
    end

    def render_error(message, status)
      render json: { error: message }, status: status
    end

    # The one address SoundCloud sends the owner back to: the one the server names, or else
    # this host's own.
    def redirect_uri
      Soundcloud.redirect_uri || soundcloud_callback_url
    end
end
