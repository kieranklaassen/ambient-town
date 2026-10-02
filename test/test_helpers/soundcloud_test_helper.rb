require "net/http"
require_relative "../support/fake_soundcloud"

# Whatever the shell exports, tests begin with no SoundCloud app configured.
Rails.configuration.x.soundcloud.then do |soundcloud|
  soundcloud.client_id = soundcloud.client_secret = soundcloud.redirect_uri = nil
  soundcloud.api_base = soundcloud.auth_base = nil
end

module SoundcloudTestHelper
  # As if the owner had registered an app, with a FakeSoundcloud the block can steer standing in
  # for both of SoundCloud's hosts.
  def with_fake_soundcloud(client_id: "test-client", client_secret: "test-secret")
    fake = FakeSoundcloud.new.start
    with_soundcloud(client_id: client_id, client_secret: client_secret, api_base: fake.url, auth_base: fake.url) { yield fake }
  ensure
    fake&.stop
  end

  def with_soundcloud(**settings)
    soundcloud = Rails.configuration.x.soundcloud
    previous = settings.keys.index_with { |setting| soundcloud[setting] }
    settings.each { |setting, value| soundcloud[setting] = value }
    yield
  ensure
    previous.each { |setting, value| soundcloud[setting] = value }
  end

  # What the owner's browser does with the authorize address: it asks SoundCloud and is sent
  # back to the app. Answers with where it is sent, code and state included.
  def approve_on_soundcloud(authorize_url)
    Net::HTTP.get_response(URI(authorize_url))["location"]
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include SoundcloudTestHelper
end
