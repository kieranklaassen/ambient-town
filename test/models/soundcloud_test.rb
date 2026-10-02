require "test_helper"

class SoundcloudTest < ActiveSupport::TestCase
  test "is not configured until the server has the app's id and secret" do
    assert_not Soundcloud.configured?
    assert_equal "Set SOUNDCLOUD_CLIENT_ID and SOUNDCLOUD_CLIENT_SECRET in the server's environment and restart it.",
      Soundcloud.setup

    with_soundcloud(client_id: "an-id") do
      assert_not Soundcloud.configured?
      assert_equal "Set SOUNDCLOUD_CLIENT_SECRET in the server's environment and restart it.", Soundcloud.setup
    end

    with_soundcloud(client_id: "an-id", client_secret: "a-secret") do
      assert Soundcloud.configured?
      assert_nil Soundcloud.setup
    end
  end

  test "talks to SoundCloud's own hosts unless it is pointed elsewhere" do
    assert_equal "https://api.soundcloud.com", Soundcloud.api_base
    assert_equal "https://secure.soundcloud.com", Soundcloud.auth_base
    assert_nil Soundcloud.redirect_uri

    with_soundcloud(api_base: "http://127.0.0.1:4020", auth_base: "http://127.0.0.1:4021", redirect_uri: "https://ambient.town/soundcloud/callback") do
      assert_equal "http://127.0.0.1:4020", Soundcloud.api_base
      assert_equal "http://127.0.0.1:4021", Soundcloud.auth_base
      assert_equal "https://ambient.town/soundcloud/callback", Soundcloud.redirect_uri
    end
  end

  test "keeps to the limits the page keeps to" do
    assert_equal [ 100, 4000, 12, 30 ],
      [ Soundcloud::TITLE_LIMIT, Soundcloud::DESCRIPTION_LIMIT, Soundcloud::TAG_COUNT_LIMIT, Soundcloud::TAG_LIMIT ]
    assert_equal [ 524_288_000, 2_097_152 ], [ Soundcloud::BYTE_LIMIT, Soundcloud::COVER_BYTE_LIMIT ]
  end

  test "keeps the consent's code, state and verifier out of the log" do
    filter = ActiveSupport::ParameterFilter.new(Rails.application.config.filter_parameters)

    assert_equal({ "code" => "[FILTERED]", "state" => "[FILTERED]", "code_verifier" => "[FILTERED]" },
      filter.filter("code" => "1-123456-abc", "state" => "5f2c", "code_verifier" => "dBjftJeZ4CVP"))
  end
end
