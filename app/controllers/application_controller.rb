class ApplicationController < ActionController::Base
  include EarlyAccessGate
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # The instrument needs them. What stands in front of it for anyone to read does not, and says so.
  allow_browser versions: :modern, unless: :for_any_browser?
  # The instrument is made in the browser, out of sound, a canvas and workers. Only a page
  # that says so is rendered on the server first (WelcomesController).
  inertia_config ssr_enabled: false

  private
    def for_any_browser?
      false
    end

    # The forgery check is there because a browser sends its cookie along with
    # a request another site made it send. A device's token goes in a header
    # no site can add for another, so a request that carries a good one is the
    # device's own.
    def verified_request?
      super || find_session_by_token.present?
    end
end
