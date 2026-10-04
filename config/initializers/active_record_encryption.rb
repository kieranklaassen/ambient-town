# SoundCloud's tokens are encrypted where they are stored (see SoundcloudConnection), and so
# is the API key an account keeps for the agent (see Agent::Key). The keys may be named in the
# credentials under active_record_encryption, as Rails expects. Any that are not are derived
# from secret_key_base, so a deploy needs no further secret. Change secret_key_base and what
# was stored can no longer be read: the owner connects SoundCloud again, and whoever kept an
# API key puts it in again.
Rails.application.configure do
  named = Rails.application.credentials.active_record_encryption || {}

  %i[ primary_key deterministic_key key_derivation_salt ].each do |key|
    config.active_record.encryption[key] ||= named[key] ||
      Rails.application.key_generator.generate_key("active_record_encryption.#{key}").unpack1("H*")
  end
end
