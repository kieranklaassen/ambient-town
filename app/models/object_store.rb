# Where an account's audio is kept: the sounds of its library, the takes and audio files its
# saved pieces use, and its exports. That is the server's own disk, beside the databases,
# unless an object store is set up: a bucket spoken to in the S3 API, such as one of
# Cloudflare R2. With all four of its settings in the server's environment, audio that is
# kept from then on goes to the bucket, and the disk holds it only while it arrives.
#
# Each kept file says where it is (a blob's `service_name`), so what was kept on the disk
# before the settings were made stays there and is sent from there. Nothing is moved by
# setting them, and taking them away again, or any one of them, leaves what is in the
# bucket out of reach until all four are back.
#
# Covers and a published piece's file are not an account's own audio and stay on the disk.
module ObjectStore
  # The store's name in config/storage.yml.
  SERVICE = :r2
  # Where the bucket is, which one it is, and the key the server is let in with. The first
  # is the address Cloudflare shows as the bucket's "S3 API", up to the bucket's name:
  # https://<account id>.r2.cloudflarestorage.com
  SETTINGS = %w[ R2_ENDPOINT R2_BUCKET R2_ACCESS_KEY_ID R2_SECRET_ACCESS_KEY ].freeze
  ENDPOINT = %r{\Ahttps?://[^\s/]+\z}

  UNREACHABLE = "The server could not reach where your audio is kept. Try again in a moment."
  # By name, for a `rescue_from`, which looks a name up when something is raised.
  ERRORS = %w[ Aws::Errors::ServiceError Seahorse::Client::NetworkingError ].freeze

  class << self
    # The service audio that is kept now goes to: the store, or nothing, which is the service
    # the server was started with (the disk).
    def service(env = ENV)
      SERVICE if set_up?(env)
    end

    # What an attachment of an account's audio names as its service. It is asked each time a
    # file is attached, so nothing is decided while the app loads.
    def for_attachment
      ->(_record) { service }
    end

    def set_up?(env = ENV)
      fault(env).nil? && SETTINGS.all? { |name| value(env, name).present? }
    end

    # Builds the store's service once, as the server starts, so that settings it cannot be
    # built from are found out then and not at the first upload. A store that cannot be
    # built is not used: the server starts all the same and keeps to its disk, and `fault`
    # says why. Nothing is asked of the bucket here, so a start waits on no network.
    def prepare
      ActiveStorage::Blob.services.fetch(SERVICE) if set_up?
    rescue StandardError, LoadError => error
      @unbuilt = "#{error.class}: #{error.message}"
    end

    # Why the store is not used although something of it is set, in a sentence for the log
    # and for `bin/rails object_store:check`. Nothing when all of it is set, or none of it.
    def fault(env = ENV)
      given, missing = SETTINGS.partition { |name| value(env, name).present? }

      if @unbuilt && env.equal?(ENV)
        "The object store could not be set up from its settings (#{@unbuilt}), so audio is kept on the server's disk."
      elsif given.any? && missing.any?
        "#{missing.to_sentence} #{missing.one? ? 'is' : 'are'} not set, so audio is kept on the server's disk. " \
          "The object store needs all of #{SETTINGS.to_sentence}."
      elsif given.any? && !ENDPOINT.match?(value(env, "R2_ENDPOINT"))
        "R2_ENDPOINT is not an address like https://<account id>.r2.cloudflarestorage.com (no path, no bucket name), " \
          "so audio is kept on the server's disk."
      end
    end

    # Where audio that is kept now goes, in a few words, with nothing of the key in it.
    def summary(env = ENV)
      set_up?(env) ? "the bucket #{value(env, 'R2_BUCKET')} at #{value(env, 'R2_ENDPOINT')}" : "the server's disk"
    end

    # What a call to the store raises when it cannot be reached or says no, for a `rescue`
    # where the call is made. The library that speaks to the store is loaded only where one
    # is set up, so on a server without one these are no classes at all, and nothing.
    def errors
      ERRORS.filter_map(&:safe_constantize)
    end

    # Whether a kept file is in a store, where it has no path on the server's disk.
    def holds?(attached)
      !attached.service.respond_to?(:path_for)
    end

    # Whether a kept file's own service can be asked for it at all. A file that went to the
    # store is the store's whatever the settings say today: with them taken away again, only
    # some of them left, or changed to what no service can be built from, the store has no
    # entry in config/storage.yml and there is nothing to ask.
    def reaches?(attached)
      attached.service.present?
    rescue StandardError, LoadError
      false
    end

    private
      def value(env, name)
        env[name].to_s.strip
      end
  end
end
