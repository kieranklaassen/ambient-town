require "net/http"
require_relative "../support/fake_every"

# Whatever the shell exports, tests begin with nothing of Every's configured: Sign in with Every is off.
Rails.configuration.x.every.then do |every|
  every.client_id = every.client_secret = every.site_base = nil
end

module EveryTestHelper
  # Where Every sends a test's browser back to.
  EVERY_CALLBACK = "http://www.example.com/every/callback"

  # As if Every's team had issued a client, with a FakeEvery the block can steer standing in
  # for Every's sign-in.
  def with_fake_every(client_id: "test-client", client_secret: "test-secret")
    fake = FakeEvery.new(client_id: client_id, client_secret: client_secret, return_addresses: [ EVERY_CALLBACK ]).start
    with_every(client_id: client_id, client_secret: client_secret, site_base: fake.url) { yield fake }
  ensure
    fake&.stop
  end

  def with_every(**settings)
    every = Rails.configuration.x.every
    previous = settings.keys.index_with { |setting| every[setting] }
    settings.each { |setting, value| every[setting] = value }
    yield
  ensure
    previous.each { |setting, value| every[setting] = value }
  end

  # What the browser does with the authorize address: it asks Every and is sent back to the
  # site. Answers with where it is sent, code and state included.
  def answer_at_every(authorize_url)
    Net::HTTP.get_response(URI(authorize_url))["location"]
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include EveryTestHelper
end
