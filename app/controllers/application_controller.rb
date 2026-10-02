class ApplicationController < ActionController::Base
  include EarlyAccessGate
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  private
    # The forgery check is there because a browser sends its cookie along with
    # a request another site made it send. A device's token goes in a header
    # no site can add for another, so a request that carries a good one is the
    # device's own.
    def verified_request?
      super || find_session_by_token.present?
    end
end
