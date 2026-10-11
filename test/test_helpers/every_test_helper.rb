require "net/http"
require_relative "../support/fake_every"

# Whatever the shell exports, tests begin with nothing of Every's configured: the door is off.
Rails.configuration.x.every.then do |every|
  every.api_key = every.client_id = every.client_secret = nil
  every.api_base = every.site_base = nil
end

module EveryTestHelper
  # Where Every sends a test's browser back to.
  EVERY_CALLBACK = "http://www.example.com/every/callback"

  # As if Every's team had issued a key and a client, with a FakeEvery the block can steer
  # standing in for both of Every's hosts. The door also needs a site code: with_early_access.
  def with_fake_every(api_key: "test-key", client_id: "test-client", client_secret: "test-secret")
    fake = FakeEvery.new(api_key: api_key, client_id: client_id, client_secret: client_secret,
      return_addresses: [ EVERY_CALLBACK ]).start
    with_every(api_key: api_key, client_id: client_id, client_secret: client_secret, api_base: fake.url, site_base: fake.url) { yield fake }
  ensure
    fake&.stop
  end

  # The door on: Every's settings pointing at the stand-in, and a site code.
  def with_door
    with_fake_every do |fake|
      with_early_access { yield fake }
    end
  end

  def with_every(**settings)
    every = Rails.configuration.x.every
    previous = settings.keys.index_with { |setting| every[setting] }
    settings.each { |setting, value| every[setting] = value }
    yield
  ensure
    previous.each { |setting, value| every[setting] = value }
  end

  # What the visitor's browser does with the authorize address: it asks Every and is sent back
  # to the site. Answers with where it is sent, code and state included, or nil when Every
  # sends it nowhere.
  def answer_at_every(authorize_url)
    Net::HTTP.get_response(URI(authorize_url))["location"]
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include EveryTestHelper
end
