# The Every door on the landing page goes through a product key and a sign-in client that
# Every's team issues (see Every and docs/every-door.md). They are the owner's to supply, from
# the environment. Without them there is no door.
Rails.application.configure do
  config.x.every.api_key = ENV["EVERY_API_KEY"].presence
  config.x.every.client_id = ENV["EVERY_CLIENT_ID"].presence
  config.x.every.client_secret = ENV["EVERY_CLIENT_SECRET"].presence

  # Other hosts speaking Every's API and its sign-in: test/support/fake_every.rb.
  config.x.every.api_base = ENV["EVERY_API_BASE"].presence
  config.x.every.site_base = ENV["EVERY_SITE_BASE"].presence
end

# Says in the log, once the server is up, that the door is on, and says as an error why it is
# off when the owner has begun to set it up. Neither is a reason for the server not to start.
Rails.application.config.after_initialize do
  if (fault = Every.fault)
    Rails.logger.error "Every door: #{fault}"
  elsif Every.door?
    Rails.logger.info "The Every door is on."
  end
end
