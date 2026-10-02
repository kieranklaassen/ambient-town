# Uploading to SoundCloud goes through an app the owner registers there (see Soundcloud).
# Its id and secret are the owner's to supply, from the environment or the Rails credentials.
Rails.application.configure do
  credentials = Rails.application.credentials.soundcloud || {}

  config.x.soundcloud.client_id = ENV["SOUNDCLOUD_CLIENT_ID"].presence || credentials[:client_id]
  config.x.soundcloud.client_secret = ENV["SOUNDCLOUD_CLIENT_SECRET"].presence || credentials[:client_secret]

  # SoundCloud allows an app one redirect address. Unset, it is /soundcloud/callback on
  # whichever host the owner connects from.
  config.x.soundcloud.redirect_uri = ENV["SOUNDCLOUD_REDIRECT_URI"].presence || credentials[:redirect_uri]

  # Another host speaking SoundCloud's API: test/support/fake_soundcloud.rb.
  config.x.soundcloud.api_base = ENV["SOUNDCLOUD_API_BASE"].presence || credentials[:api_base]
  config.x.soundcloud.auth_base = ENV["SOUNDCLOUD_AUTH_BASE"].presence || credentials[:auth_base]
end
