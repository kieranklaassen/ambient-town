# Sign in with Every goes through an OAuth client that Every's team issues (see Every and
# docs/every-sign-in.md). Its id and secret are the owner's to supply, from the environment or
# the Rails credentials. Without both there is no Sign in with Every.
Rails.application.configure do
  credentials = Rails.application.credentials.every || {}

  config.x.every.client_id = ENV["EVERY_CLIENT_ID"].presence || credentials[:client_id]
  config.x.every.client_secret = ENV["EVERY_CLIENT_SECRET"].presence || credentials[:client_secret]

  # Another host speaking Every's sign-in: test/support/fake_every.rb.
  config.x.every.site_base = ENV["EVERY_SITE_BASE"].presence || credentials[:site_base]
end

# Says in the log, once the server is up, that Sign in with Every is on, and says as an error
# why it is off when the owner has begun to set it up. Neither is a reason not to start.
Rails.application.config.after_initialize do
  if (fault = Every.fault)
    Rails.logger.error "Every: #{fault}"
  elsif Every.sign_in?
    Rails.logger.info "Sign in with Every is on."
  end
end
