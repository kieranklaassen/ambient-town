require "test_helper"

class SoundcloudConnectionTest < ActiveSupport::TestCase
  REDIRECT_URI = "https://ambient.town/soundcloud/callback"

  setup { @user = users(:owner) }

  test "keeps the tokens where reading the database does not give them away" do
    connection = connect(access_token: "access-in-clear", refresh_token: "refresh-in-clear")

    assert_no_match(/in-clear/, stored_tokens.join)
    assert_equal [ "access-in-clear", "refresh-in-clear" ], [ connection.reload.access_token, connection.refresh_token ]
  end

  test "hands out the stored access token while it is fresh" do
    with_fake_soundcloud do |fake|
      held = fake.issue_tokens
      connection = connect(**held.slice(:access_token, :refresh_token), expires_at: 10.minutes.from_now)

      assert_equal held[:access_token], connection.fresh_access_token
      assert_empty fake.requests
    end
  end

  test "refreshes an expired token once, with the address the connect used, and keeps the new pair" do
    with_fake_soundcloud do |fake|
      freeze_time
      held = fake.issue_tokens
      connection = connect(**held.slice(:access_token, :refresh_token), expires_at: 1.second.ago)

      fresh = connection.fresh_access_token

      assert_not_equal held[:access_token], fresh
      assert_equal "fake-artist", Soundcloud::Client.new(access_token: fresh).me.username
      assert_equal({ "grant_type" => "refresh_token", "refresh_token" => held[:refresh_token], "redirect_uri" => REDIRECT_URI },
        fake.requests.first.fields.slice("grant_type", "refresh_token", "redirect_uri"))

      connection.reload
      assert_equal fresh, connection.access_token
      assert_not_equal held[:refresh_token], connection.refresh_token
      assert_equal FakeSoundcloud::EXPIRES_IN.seconds.from_now, connection.expires_at
      assert_no_match(/#{fresh}|#{connection.refresh_token}/, stored_tokens.join)

      assert_equal fresh, connection.fresh_access_token
      assert_equal 1, token_requests(fake)
    end
  end

  test "a token about to run out is refreshed before a call is made with it" do
    with_fake_soundcloud do |fake|
      held = fake.issue_tokens
      connection = connect(**held.slice(:access_token, :refresh_token), expires_at: 30.seconds.from_now)

      assert_not_equal held[:access_token], connection.fresh_access_token
      assert_equal 1, token_requests(fake)
    end
  end

  test "a refused refresh asks for a reconnect and keeps the row" do
    with_fake_soundcloud do |fake|
      connection = connect(refresh_token: "refresh-soundcloud-forgot", expires_at: 1.second.ago)

      assert_raises(Soundcloud::Unauthorized) { connection.fresh_access_token }
      assert_predicate connection.reload, :needs_reconnect?

      # Until the owner connects again there is nothing to ask SoundCloud for.
      assert_raises(Soundcloud::Unauthorized) { connection.fresh_access_token }
      assert_equal 1, token_requests(fake)
    end
  end

  test "a refresh refused because another one got there first uses the pair that one stored" do
    with_fake_soundcloud do |fake|
      held = fake.issue_tokens
      first = connect(**held.slice(:access_token, :refresh_token), expires_at: 1.second.ago)
      second = SoundcloudConnection.find(first.id)

      winner = first.fresh_access_token

      assert_equal winner, second.fresh_access_token
      assert_equal 2, token_requests(fake)
      assert_not_predicate first.reload, :needs_reconnect?
      assert_equal winner, first.access_token
    end
  end

  test "a refresh made from a pair that was replaced meanwhile leaves the newer pair alone" do
    with_fake_soundcloud do |fake|
      stale = connect(**fake.issue_tokens.slice(:access_token, :refresh_token), expires_at: 1.second.ago)
      newer = fake.issue_tokens
      SoundcloudConnection.find(stale.id).update!(**newer.slice(:access_token, :refresh_token), expires_at: 1.hour.from_now)

      assert_equal newer[:access_token], stale.fresh_access_token
      assert_equal newer[:refresh_token], stale.reload.refresh_token
    end
  end

  test "tokens that can no longer be read ask for a reconnect" do
    connection = connect(expires_at: 10.minutes.from_now)
    SoundcloudConnection.where(id: connection.id).update_all("access_token = 'unreadable', refresh_token = 'unreadable'")

    assert_raises(Soundcloud::Unauthorized) { connection.reload.fresh_access_token }
    assert_predicate connection.reload, :needs_reconnect?
  end

  test "goes with its account" do
    connect

    assert_difference -> { SoundcloudConnection.count }, -1 do
      @user.destroy!
    end
  end

  private
    def connect(access_token: "access-held", refresh_token: "refresh-held", expires_at: 1.hour.from_now)
      @user.create_soundcloud_connection!(access_token: access_token, refresh_token: refresh_token, expires_at: expires_at,
        redirect_uri: REDIRECT_URI, urn: "soundcloud:users:1", username: "fake-artist", permalink_url: "https://soundcloud.com/fake-artist")
    end

    # The token columns as they sit in the database.
    def stored_tokens
      SoundcloudConnection.lease_connection.select_rows("SELECT access_token, refresh_token FROM soundcloud_connections").flatten
    end

    def token_requests(fake)
      fake.requests.count { |request| request.path == "/oauth/token" }
    end
end
