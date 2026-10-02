# The SoundCloud app this server uploads through: whether the owner has set one up, the limits
# the page keeps to as well, and the ways a call to SoundCloud ends badly.
module Soundcloud
  API_BASE = "https://api.soundcloud.com"
  AUTH_BASE = "https://secure.soundcloud.com"

  # The same numbers as app/frontend/pages/live/soundcloud/track-text.ts.
  TITLE_LIMIT = 100
  DESCRIPTION_LIMIT = 4000
  TAG_COUNT_LIMIT = 12
  TAG_LIMIT = 30
  BYTE_LIMIT = 500.megabytes
  COVER_BYTE_LIMIT = 2.megabytes

  # What the app cannot work without. Each is read from the environment variable of the same
  # name with SOUNDCLOUD_ in front.
  REQUIRED_SETTINGS = %i[ client_id client_secret ].freeze

  # The message is one short sentence. It never carries a response body or anything secret.
  class Error < StandardError; end

  # SoundCloud answered and said no. The message is its own.
  class Refused < Error
    attr_reader :status

    def initialize(status, message)
      @status = status
      super(message)
    end
  end

  # SoundCloud no longer accepts the sign-in: the owner has to connect again.
  class Unauthorized < Error
    def initialize(message = "SoundCloud no longer accepts this sign-in.")
      super
    end
  end

  # SoundCloud gave no answer: it could not be reached, or the connection was lost.
  class Unreachable < Error
    def initialize(cut_off:)
      @cut_off = cut_off
      super(cut_off ? "The connection to SoundCloud was cut off." : "SoundCloud could not be reached.")
    end

    # Whether the request had begun to leave. If so SoundCloud may have acted on it all the same.
    def cut_off?
      @cut_off
    end
  end

  class << self
    def configured?
      missing_settings.empty?
    end

    # What the owner has to set before anything here works, or nil once it is set.
    def setup
      "Set #{missing_settings.to_sentence} in the server's environment and restart it." unless configured?
    end

    def client_id
      settings.client_id
    end

    def client_secret
      settings.client_secret
    end

    # The one address SoundCloud sends the owner back to, when the server names it. Otherwise it
    # is the /soundcloud/callback of whichever host the owner connects from.
    def redirect_uri
      settings.redirect_uri
    end

    def api_base
      settings.api_base || API_BASE
    end

    def auth_base
      settings.auth_base || AUTH_BASE
    end

    private
      def settings
        Rails.configuration.x.soundcloud
      end

      def missing_settings
        REQUIRED_SETTINGS.reject { |setting| settings[setting].present? }.map { |setting| "SOUNDCLOUD_#{setting.to_s.upcase}" }
      end
  end
end
