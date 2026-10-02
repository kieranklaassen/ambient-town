require "digest"

# A secret_key_base that is no secret. The first commit of this repository carried
# config/master.key, so the secret_key_base that key opened is in git history for anyone
# who can read the repository. It signs the session cookie: whoever holds it can sign
# themselves in as the owner. Production refuses to run on it (see the initializer), and
# DEPLOYING.md has the commands that replace it.
module PublishedSecret
  # SHA-256, so that this file gives nothing away.
  FINGERPRINTS = %w[ 295cbcfb57fad4b8c889f6815d9bfc04ceb1d0977fd8341cf0a49235977abb6c ].freeze

  class << self
    def include?(secret_key_base)
      FINGERPRINTS.include?(Digest::SHA256.hexdigest(secret_key_base.to_s))
    end

    def refuse(secret_key_base)
      if include?(secret_key_base)
        raise "This secret_key_base is in the repository's git history, where it lets anyone who reads it sign in as the owner. " \
              "Make new credentials before deploying: see DEPLOYING.md."
      end
    end
  end
end
