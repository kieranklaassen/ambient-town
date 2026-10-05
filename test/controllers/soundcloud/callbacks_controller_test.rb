require "test_helper"

class Soundcloud::CallbacksControllerTest < ActionDispatch::IntegrationTest
  NOT_ASKED = "This approval was already used, or it was not asked for from this browser."

  setup do
    @user = users(:owner)
    sign_in_as(@user)
  end

  test "a callback with the state the connect began with stores the account and tells the app's tab" do
    with_fake_soundcloud do |fake|
      # The grant runs out a number of seconds from when it was made: on a busy machine a clock that runs is a second on.
      freeze_time
      post soundcloud_connection_path
      verifier = session[:soundcloud_verifier]
      callback = approve_on_soundcloud(response.location)

      get callback

      assert_response :success
      assert_page "connected", "Connected to SoundCloud as fake-artist."

      connection = @user.soundcloud_connection
      assert_equal [ "soundcloud:users:1", "fake-artist", "https://soundcloud.com/fake-artist" ],
        [ connection.urn, connection.username, connection.permalink_url ]
      assert_equal "http://www.example.com/soundcloud/callback", connection.redirect_uri
      assert_not_predicate connection, :needs_reconnect?
      assert_equal FakeSoundcloud::EXPIRES_IN, (connection.expires_at - Time.current).round

      assert_equal "fake-artist", Soundcloud::Client.new(access_token: connection.access_token).me.username
      assert_no_match(/#{connection.access_token}|#{connection.refresh_token}/, stored_tokens.join)

      secrets = [ connection.access_token, connection.refresh_token, verifier, code_in(callback) ]
      assert_no_match Regexp.union(secrets), response.body
    end
  end

  test "the page is its own: no bundle, no live page" do
    with_fake_soundcloud do
      connect

      assert_dom "title", "Ambient Town"
      assert_dom "script[src]", count: 0
      assert_dom "link[rel=stylesheet]", count: 0
      assert_dom "[data-page]", count: 0
    end
  end

  test "the state and the verifier are gone from the session once the callback has run" do
    with_fake_soundcloud do
      connect

      assert_nil session[:soundcloud_state]
      assert_nil session[:soundcloud_verifier]
    end
  end

  test "a callback with another state stores nothing, and spends the connect it interrupted" do
    with_fake_soundcloud do |fake|
      post soundcloud_connection_path
      callback = approve_on_soundcloud(response.location)

      get callback.sub(/state=[^&]+/, "state=someone-elses")

      assert_response :unprocessable_entity
      assert_page "failed", NOT_ASKED
      assert_equal 0, SoundcloudConnection.count

      get callback

      assert_page "failed", NOT_ASKED
      assert_equal 0, SoundcloudConnection.count
      assert_equal 0, token_requests(fake)
    end
  end

  test "a callback with no connect begun in this browser stores nothing" do
    with_fake_soundcloud do |fake|
      get soundcloud_callback_path(code: "code-nobody-asked-for", state: "made-up")

      assert_response :unprocessable_entity
      assert_page "failed", NOT_ASKED
      assert_equal 0, SoundcloudConnection.count
      assert_empty fake.requests
    end
  end

  test "a consent the owner declined stores nothing and says so" do
    with_fake_soundcloud do |fake|
      post soundcloud_connection_path

      get soundcloud_callback_path(error: "access_denied", state: session[:soundcloud_state])

      assert_response :unprocessable_entity
      assert_page "failed", "The connection was declined on SoundCloud, so no account was connected."
      assert_equal 0, SoundcloudConnection.count
      assert_equal 0, token_requests(fake)
    end
  end

  test "reloading a used callback URL does not exchange a second time" do
    with_fake_soundcloud do |fake|
      post soundcloud_connection_path
      callback = approve_on_soundcloud(response.location)
      get callback
      held = @user.soundcloud_connection.access_token

      get callback

      assert_page "failed", NOT_ASKED
      assert_equal 1, token_requests(fake)
      assert_equal held, @user.reload.soundcloud_connection.access_token
    end
  end

  test "an exchange SoundCloud refuses stores nothing and says so" do
    with_fake_soundcloud do |fake|
      post soundcloud_connection_path
      callback = approve_on_soundcloud(response.location)
      fake.refuse :token, 400, "invalid_grant"

      get callback

      assert_response :unprocessable_entity
      assert_page "failed", "SoundCloud did not complete the sign-in, so no account was connected."
      assert_equal 0, SoundcloudConnection.count
    end
  end

  test "an exchange answered with a yes that holds no tokens stores nothing and says so" do
    with_fake_soundcloud do |fake|
      post soundcloud_connection_path
      callback = approve_on_soundcloud(response.location)
      fake.refuse :token, 200, "Down for maintenance."

      get callback

      assert_response :unprocessable_entity
      assert_page "failed", "SoundCloud did not complete the sign-in, so no account was connected."
      assert_equal 0, SoundcloudConnection.count
    end
  end

  test "the tokens are kept when SoundCloud will not say whose they are" do
    with_fake_soundcloud do |fake|
      post soundcloud_connection_path
      callback = approve_on_soundcloud(response.location)
      fake.refuse :me, 500

      get callback

      assert_response :success
      assert_page "connected", "Connected to SoundCloud."

      connection = @user.soundcloud_connection
      assert_nil connection.username
      assert_equal "fake-artist", Soundcloud::Client.new(access_token: connection.access_token).me.username
    end
  end

  test "connecting again replaces a sign-in SoundCloud had stopped accepting" do
    with_fake_soundcloud do
      connect
      @user.soundcloud_connection.require_reconnect
      stopped = @user.soundcloud_connection.access_token

      connect

      connection = SoundcloudConnection.sole
      assert_not_predicate connection, :needs_reconnect?
      assert_not_equal stopped, connection.access_token
      assert_equal "fake-artist", Soundcloud::Client.new(access_token: connection.access_token).me.username
    end
  end

  test "connecting again replaces a sign-in stored under a secret the server no longer has" do
    with_fake_soundcloud do
      connect
      SoundcloudConnection.update_all("access_token = 'unreadable', refresh_token = 'unreadable', needs_reconnect = 1")

      connect

      assert_response :success
      connection = SoundcloudConnection.sole
      assert_not_predicate connection, :needs_reconnect?
      assert_equal @user, connection.user
      assert_equal "fake-artist", Soundcloud::Client.new(access_token: connection.access_token).me.username
    end
  end

  test "signed out, the callback goes to the login page" do
    sign_out

    get soundcloud_callback_path(code: "code-made-up", state: "made-up")

    assert_redirected_to new_session_path
  end

  test "nothing the consent trades in is written to the log" do
    with_fake_soundcloud do
      log = logged do
        post soundcloud_connection_path
        @verifier, @state = session[:soundcloud_verifier], session[:soundcloud_state]
        @callback = approve_on_soundcloud(response.location)
        get @callback
      end

      connection = @user.soundcloud_connection
      assert_match "/soundcloud/callback", log
      assert_no_match Regexp.union(connection.access_token, connection.refresh_token, @verifier, @state, code_in(@callback)), log
    end
  end

  private
    # The owner presses Connect and approves on SoundCloud's page.
    def connect
      post soundcloud_connection_path
      get approve_on_soundcloud(response.location)
    end

    # The page says how it went in one sentence, and tells the app's tab the same in a word.
    def assert_page(outcome, sentence)
      assert_dom "p", sentence
      assert_dom "p", "You can close this tab."
      assert_dom "script", /new BroadcastChannel\("ambient-soundcloud"\)\.postMessage\(\{ outcome: "#{outcome}" \}\)/
    end

    def code_in(callback)
      URI.decode_www_form(URI(callback).query).to_h.fetch("code")
    end

    # The token columns as they sit in the database.
    def stored_tokens
      SoundcloudConnection.lease_connection.select_rows("SELECT access_token, refresh_token FROM soundcloud_connections").flatten
    end

    def token_requests(fake)
      fake.requests.count { |request| request.path == "/oauth/token" }
    end

    # Everything Rails logs while the block runs, SQL included.
    def logged
      log = StringIO.new
      logger = ActiveSupport::Logger.new(log)
      Rails.logger.broadcast_to(logger)
      yield
      log.string
    ensure
      Rails.logger.stop_broadcasting_to(logger)
    end
end
