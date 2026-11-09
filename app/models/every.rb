# Every, as Sign in with Every uses it: whether the owner has set it up, and the ways a call to
# Every ends badly.
module Every
  SITE_BASE = "https://every.to"

  # What Sign in with Every cannot work without: the id and secret of a client of Every's
  # sign-in. Each is read from the environment variable of the same name with EVERY_ in front.
  REQUIRED_SETTINGS = %i[ client_id client_secret ].freeze

  # The tags the press carries to Every, so that Every can count who came from here. Every
  # keeps tags on an account made from a public page whose address carries them; whether its
  # sign-in page is such a page has never been tried.
  TAGS = { utm_source: "ambient.town", utm_medium: "referral", utm_campaign: "sign_in" }.freeze

  # The message is one short sentence for the log. It never carries a response body, an
  # address or the secret.
  class Error < StandardError; end

  # Every answered and said no.
  class Refused < Error
    attr_reader :status

    def initialize(status, message)
      @status = status
      super(message)
    end
  end

  # Every gave no answer: it could not be reached, or the wait for it ran out.
  class Unreachable < Error
    def initialize(message = "Every could not be reached.")
      super
    end
  end

  # Who Every says signed in: its own id for them, their address and their name.
  Member = Data.define(:id, :email_address, :name)

  class << self
    def configured?
      missing_settings.empty?
    end

    # Whether the sign-in pages offer Sign in with Every, and whether its addresses answer. A
    # site that is its owner's alone signs in nobody else, so it has none.
    def sign_in?
      configured? && !owner_only?
    end

    # Why Sign in with Every is off although the owner has begun to set it up, or nil.
    def fault
      if configured?
        "Every's settings are here but the site is its owner's alone, so Sign in with Every stays off." if owner_only?
      elsif missing_settings.size < REQUIRED_SETTINGS.size
        "Set #{missing_settings.to_sentence} in the server's environment and restart it. Sign in with Every stays off until then."
      end
    end

    def client_id
      settings.client_id
    end

    def client_secret
      settings.client_secret
    end

    # Where Every's sign-in answers: the authorize address, the token call and userinfo.
    def site_base
      settings.site_base || SITE_BASE
    end

    private
      def settings
        Rails.configuration.x.every
      end

      def owner_only?
        Rails.configuration.x.owner_only.present?
      end

      def missing_settings
        REQUIRED_SETTINGS.reject { |setting| settings[setting].present? }.map { |setting| "EVERY_#{setting.to_s.upcase}" }
      end
  end
end
