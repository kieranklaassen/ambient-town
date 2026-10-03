# What the page asks for with `fetch` on the signed-in owner's behalf: answers
# are JSON, and a refusal says why in words the page can show, where a
# redirect to the login page would be of no use.
module AccountEndpoint
  extend ActiveSupport::Concern

  SIGN_IN = "Sign in to save sessions and open them again."

  included do
    # A device has no page to reload. One that sends or changes something with
    # a token that has ended is told what it is told when it asks for something.
    rescue_from ActionController::InvalidAuthenticityToken do
      device_token? ? request_device_sign_in : render_error("This page is out of date. Reload it and try again.", :unprocessable_entity)
    end
  end

  private
    def request_authentication
      render_error SIGN_IN, :unauthorized
    end

    def render_error(message, status)
      render json: { error: message }, status: status
    end

    # A kept audio file, as bytes to save. It is handed over as the file it is
    # on disk, so the web server in front sends it or Rack reads it a piece at a
    # time: read whole first, a long recording would be held in memory once for
    # every fetch of it. The storage is the disk of config/storage.yml.
    def send_audio(audio, **options)
      send_file audio.service.path_for(audio.key), disposition: "attachment", **options
    end
end
