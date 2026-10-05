require "test_helper"
require "test_helpers/soundcloud_upload_test_helper"

class Soundcloud::ConnectionsControllerTest < ActionDispatch::IntegrationTest
  include SoundcloudUploadTestHelper

  SETUP = "Set SOUNDCLOUD_CLIENT_ID and SOUNDCLOUD_CLIENT_SECRET in the server's environment and restart it."

  setup { @user = users(:owner) }

  test "signed out, the page is told so as JSON and connect goes to the login page" do
    get soundcloud_connection_path
    assert_response :unauthorized
    assert_equal "Sign in to upload to SoundCloud.", response.parsed_body["error"]

    delete soundcloud_connection_path
    assert_response :unauthorized
    assert_equal "Sign in to upload to SoundCloud.", response.parsed_body["error"]

    post soundcloud_connection_path
    assert_redirected_to new_session_path
  end

  test "unconfigured, show says what to set and which address to register, and connect says the same" do
    sign_in_as(@user)

    get soundcloud_connection_path
    assert_response :success
    assert_equal({ "configured" => false, "setup" => SETUP, "redirect_uri" => "http://www.example.com/soundcloud/callback",
                   "draft" => false, "connection" => nil, "upload" => nil }, response.parsed_body)

    post soundcloud_connection_path
    assert_response :service_unavailable
    assert_dom "p", SETUP
    assert_dom "p", "You can close this tab."
    assert_nil session[:soundcloud_state]
  end

  test "show says whether the server has a model key to draft with" do
    sign_in_as(User.owner)

    with_ruby_llm(anthropic_api_key: "test-key") { get soundcloud_connection_path }
    assert_equal true, response.parsed_body["draft"]
  end

  test "connect sends the owner to SoundCloud with a state and a challenge that the session holds the answer to" do
    sign_in_as(@user)

    with_fake_soundcloud do |fake|
      post soundcloud_connection_path

      assert_response :redirect
      assert_equal "#{fake.url}/authorize", response.location.split("?").first
      asked = URI.decode_www_form(URI(response.location).query).to_h
      assert_equal({ "client_id" => "test-client", "redirect_uri" => "http://www.example.com/soundcloud/callback",
                     "response_type" => "code", "code_challenge_method" => "S256" },
        asked.except("state", "code_challenge"))

      assert_operator session[:soundcloud_state].length, :>=, 32
      assert_equal session[:soundcloud_state], asked["state"]
      assert_equal Base64.urlsafe_encode64(Digest::SHA256.digest(session[:soundcloud_verifier]), padding: false), asked["code_challenge"]
    end
  end

  test "each connect asks with a state and a verifier of its own" do
    sign_in_as(@user)

    with_fake_soundcloud do
      post soundcloud_connection_path
      first = session.to_h.slice("soundcloud_state", "soundcloud_verifier")
      post soundcloud_connection_path

      assert_not_equal first["soundcloud_state"], session[:soundcloud_state]
      assert_not_equal first["soundcloud_verifier"], session[:soundcloud_verifier]
    end
  end

  test "connect is refused in words from another address than the one SoundCloud sends the owner back to" do
    sign_in_as(@user)

    with_fake_soundcloud do
      with_soundcloud(redirect_uri: "https://ambient.town/soundcloud/callback") do
        post soundcloud_connection_path
        assert_response :unprocessable_entity
        assert_dom "p", "SoundCloud sends you back to https://ambient.town, so connect from there."
        assert_nil session[:soundcloud_state]

        get soundcloud_connection_path
        assert_equal "https://ambient.town/soundcloud/callback", response.parsed_body["redirect_uri"]
      end

      with_soundcloud(redirect_uri: "http://www.example.com/soundcloud/callback?from=ambient") do
        post soundcloud_connection_path
        assert_response :redirect
        assert_equal "http://www.example.com/soundcloud/callback?from=ambient",
          URI.decode_www_form(URI(response.location).query).to_h["redirect_uri"]
      end
    end
  end

  test "show after connecting names the account, with nothing like a token in it" do
    sign_in_as(@user)

    with_fake_soundcloud do
      connect

      get soundcloud_connection_path
      assert_response :success
      assert_equal({ "configured" => true, "setup" => nil, "redirect_uri" => "http://www.example.com/soundcloud/callback",
                     "draft" => false, "upload" => nil,
                     "connection" => { "username" => "fake-artist", "permalink_url" => "https://soundcloud.com/fake-artist", "needs_reconnect" => false } },
        response.parsed_body)

      connection = @user.soundcloud_connection
      assert_no_match(/token|secret|code|verifier|state|#{connection.access_token}|#{connection.refresh_token}/, response.body)
    end
  end

  test "show says so when SoundCloud has stopped accepting the sign-in" do
    sign_in_as(@user)

    with_fake_soundcloud do
      connect
      @user.soundcloud_connection.require_reconnect

      get soundcloud_connection_path
      assert_equal({ "username" => "fake-artist", "permalink_url" => "https://soundcloud.com/fake-artist", "needs_reconnect" => true },
        response.parsed_body["connection"])
    end
  end

  test "show never asks SoundCloud anything" do
    sign_in_as(@user)

    with_fake_soundcloud do |fake|
      connect
      asked = fake.requests.size

      get soundcloud_connection_path
      assert_equal asked, fake.requests.size
    end
  end

  test "destroy forgets the connection, and show then reports none" do
    sign_in_as(@user)

    with_fake_soundcloud do
      connect

      assert_difference -> { SoundcloudConnection.count }, -1 do
        delete soundcloud_connection_path
      end
      assert_response :success
      assert_equal true, response.parsed_body["configured"]
      assert_nil response.parsed_body["connection"]

      get soundcloud_connection_path
      assert_nil response.parsed_body["connection"]
    end
  end

  test "show includes the account's latest upload, as it reads now" do
    sign_in_as(@user)

    with_fake_soundcloud do
      connect
      create_upload.fail_with "The title is taken."
      create_upload(user: users(:other), uid: OTHER_UID)
      stage_upload(uid: OTHER_UID).claim

      get soundcloud_connection_path
      assert_equal({ "uid" => OTHER_UID, "status" => "sending", "title" => "Drift in D dorian", "description" => "Two sounds, 2′04″.",
                     "tags" => [ "ambient", "tape loop" ], "sharing" => "private", "byte_size" => 40_000, "bytes_received" => 40_000,
                     "duration" => 124.5, "permalink_url" => nil, "cover" => "none", "error" => nil, "can_retry" => false,
                     "username" => "fake-artist" }, response.parsed_body["upload"])

      travel 31.minutes
      get soundcloud_connection_path
      assert_equal [ OTHER_UID, "interrupted", true ], response.parsed_body["upload"].values_at("uid", "status", "can_retry")
      assert_no_match(/token|secret|code|verifier|state/, response.body)
    end
  end

  test "destroy is refused while an upload is running, and goes through once it has ended" do
    sign_in_as(@user)

    with_fake_soundcloud do
      connect
      upload = stage_upload

      assert_no_difference -> { SoundcloudConnection.count } do
        delete soundcloud_connection_path
      end
      assert_response :conflict
      assert_equal({ "error" => "An upload is running; disconnect when it ends." }, response.parsed_body)

      upload.fail_with "The title is taken."
      assert_difference -> { SoundcloudConnection.count }, -1 do
        delete soundcloud_connection_path
      end
      assert_response :success
      assert_nil response.parsed_body["connection"]
      assert_equal [ UID, "failed" ], response.parsed_body["upload"].values_at("uid", "status")
    end
  end

  test "with auto-login on, a tunnel's visitor is refused and the owner at localhost is served" do
    with_auto_login do
      host! "quiet-river.trycloudflare.com"

      get soundcloud_connection_path, env: { "REMOTE_ADDR" => "127.0.0.1" }
      assert_response :forbidden
      assert_equal "While auto-login is on, SoundCloud is only available at localhost.", response.parsed_body["error"]

      post soundcloud_connection_path, env: { "REMOTE_ADDR" => "127.0.0.1" }
      assert_response :forbidden

      get soundcloud_callback_path, env: { "REMOTE_ADDR" => "127.0.0.1" }
      assert_response :forbidden

      # A forwarded host is the visitor's to write: saying localhost in one opens nothing.
      get soundcloud_connection_path, headers: { "X-Forwarded-Host" => "localhost" }, env: { "REMOTE_ADDR" => "127.0.0.1" }
      assert_response :forbidden
      delete soundcloud_connection_path, headers: { "X-Forwarded-Host" => "localhost" }, env: { "REMOTE_ADDR" => "127.0.0.1" }
      assert_response :forbidden

      host! "localhost"

      get soundcloud_connection_path, headers: { "X-Forwarded-Host" => "localhost" }, env: { "REMOTE_ADDR" => "127.0.0.1" }
      assert_response :forbidden

      get soundcloud_connection_path, env: { "REMOTE_ADDR" => "127.0.0.1" }
      assert_response :success
      assert_equal "http://localhost/soundcloud/callback", response.parsed_body["redirect_uri"]
    end
  end

  test "a stale page is told to reload, as JSON" do
    sign_in_as(@user)

    with_forgery_protection do
      delete soundcloud_connection_path
      assert_response :unprocessable_entity
      assert_match "Reload", response.parsed_body["error"]
    end
  end

  private
    # The owner presses Connect and approves on SoundCloud's page.
    def connect
      post soundcloud_connection_path
      get approve_on_soundcloud(response.location)
    end

    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
