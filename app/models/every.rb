# Every, as the landing page's door uses it: whether the owner has set the door up, what an
# account made at the door carries, and the ways a call to Every ends badly.
module Every
  API_BASE = "https://api.every.to"
  SITE_BASE = "https://every.to"

  # What an account made at the door carries, so that Every can count them. Source and medium
  # are the ones on the landing page's link to Every (app/frontend/pages/welcome/copy.ts).
  # The campaign tells a sign-up at the door from a visit through that link.
  TAGS = { utm_source: "ambient.town", utm_medium: "referral", utm_campaign: "door" }.freeze

  # The most Every accounts the site makes in any 24 hours. The limit on one network address
  # does not stop a script that changes address, and each account made is sent Every's
  # newsletters. It is a guess: the owner changes it here.
  ACCOUNTS_A_DAY = 500

  # The most of those that one network address is made in a day, so that a script at one
  # address cannot spend the whole of the day's ceiling and close the field to everyone
  # else. An office or a school shares an address, so it is more than one household needs.
  # It is a guess too.
  ACCOUNTS_A_DAY_FROM_ONE_NETWORK_ADDRESS = 20

  # What the door cannot work without: the key of a product in Every's products API, and the
  # id and secret of a client of its sign-in. Each is read from the environment variable of
  # the same name with EVERY_ in front.
  REQUIRED_SETTINGS = %i[ api_key client_id client_secret ].freeze

  # The message is one short sentence for the log. It never carries a response body, an
  # address, the key or the secret.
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

  class << self
    def configured?
      missing_settings.empty?
    end

    # Whether the landing page and the code page offer the door, and whether the addresses
    # under /every answer. The door stands in for the site's code, so a site with no code has
    # none, and neither has a site that is its owner's alone.
    def door?
      configured? && EarlyAccess.required? && !owner_only?
    end

    # Why the door is off although the owner has begun to set it up, or nil: with nothing of
    # Every's set the door is simply off, and with all of it in place it is on.
    def fault
      if configured?
        if !EarlyAccess.required?
          "Every's settings are here but EARLY_ACCESS_PASSWORD is not set, so the door stays off."
        elsif owner_only?
          "Every's settings are here but the site is its owner's alone, so the door stays off."
        end
      elsif missing_settings.size < REQUIRED_SETTINGS.size
        "Set #{missing_settings.to_sentence} in the server's environment and restart it. The door stays off until then."
      end
    end

    def api_key
      settings.api_key
    end

    def client_id
      settings.client_id
    end

    def client_secret
      settings.client_secret
    end

    # Where Every's products API answers: the lookup and the account-making call.
    def api_base
      settings.api_base || API_BASE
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
