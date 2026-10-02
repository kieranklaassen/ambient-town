require "test_helper"

class Soundcloud::ClientTest < ActiveSupport::TestCase
  REDIRECT_URI = "https://ambient.town/soundcloud/callback"

  # The verifier and its S256 challenge from RFC 7636, appendix B.
  VERIFIER = "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"
  CHALLENGE = "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM"

  # Bytes that are no valid text in any encoding, the audio more than one read's worth of them.
  AUDIO = Random.new(7).bytes(100_000).freeze
  JPEG = Random.new(8).bytes(5_000).freeze

  teardown { File.delete(@audio.path) if @audio }

  test "sends the owner to SoundCloud with the app's id, a challenge of the verifier and the state" do
    with_soundcloud(client_id: "an-id", client_secret: "a-secret", auth_base: "https://secure.example") do
      url = URI(Soundcloud::Client.new.authorize_url(redirect_uri: REDIRECT_URI, state: "a-state", verifier: VERIFIER))

      assert_equal "https://secure.example/authorize", "#{url.scheme}://#{url.host}#{url.path}"
      assert_equal({ "client_id" => "an-id", "redirect_uri" => REDIRECT_URI, "response_type" => "code",
                     "code_challenge" => CHALLENGE, "code_challenge_method" => "S256", "state" => "a-state" },
        URI.decode_www_form(url.query).to_h)
    end
  end

  test "exchanges a code for a token pair and its expiry" do
    with_fake_soundcloud do |fake|
      freeze_time
      code = approved_code
      tokens = Soundcloud::Client.new.exchange(code: code, verifier: VERIFIER, redirect_uri: REDIRECT_URI)

      assert_equal [ "POST", "/oauth/token" ], [ fake.requests.last.verb, fake.requests.last.path ]
      assert_equal({ "grant_type" => "authorization_code", "client_id" => "test-client", "client_secret" => "test-secret",
                     "redirect_uri" => REDIRECT_URI, "code_verifier" => VERIFIER, "code" => code }, fake.requests.last.fields)

      assert_equal FakeSoundcloud::EXPIRES_IN.seconds.from_now, tokens.expires_at
      assert_predicate tokens.refresh_token, :present?
      assert_equal "fake-artist", Soundcloud::Client.new(access_token: tokens.access_token).me.username
    end
  end

  test "refreshes with the refresh token and the redirect address it is given" do
    with_fake_soundcloud do |fake|
      freeze_time
      held = fake.issue_tokens
      tokens = Soundcloud::Client.new.refresh(refresh_token: held[:refresh_token], redirect_uri: REDIRECT_URI)

      assert_equal({ "grant_type" => "refresh_token", "client_id" => "test-client", "client_secret" => "test-secret",
                     "redirect_uri" => REDIRECT_URI, "refresh_token" => held[:refresh_token] }, fake.requests.last.fields)

      assert_equal FakeSoundcloud::EXPIRES_IN.seconds.from_now, tokens.expires_at
      assert_not_equal held[:refresh_token], tokens.refresh_token
      assert_equal "fake-artist", Soundcloud::Client.new(access_token: tokens.access_token).me.username
    end
  end

  test "is unauthorized when the refresh token is spent" do
    with_fake_soundcloud do |fake|
      spent = fake.issue_tokens[:refresh_token]
      Soundcloud::Client.new.refresh(refresh_token: spent, redirect_uri: REDIRECT_URI)

      assert_raises(Soundcloud::Unauthorized) { Soundcloud::Client.new.refresh(refresh_token: spent, redirect_uri: REDIRECT_URI) }
    end
  end

  test "reads the account the access token belongs to" do
    with_fake_soundcloud do |fake|
      access_token = fake.issue_tokens[:access_token]
      account = Soundcloud::Client.new(access_token: access_token).me

      assert_equal "OAuth #{access_token}", fake.requests.last.headers["authorization"]
      assert_equal "application/json; charset=utf-8", fake.requests.last.headers["accept"]
      assert_equal [ "soundcloud:users:1", "fake-artist", "https://soundcloud.com/fake-artist" ],
        [ account.urn, account.username, account.permalink_url ]
    end
  end

  test "creates a track from a file, as Ambient and never downloadable" do
    with_fake_soundcloud do |fake|
      access_token = fake.issue_tokens[:access_token]
      track = Soundcloud::Client.new(access_token: access_token).create_track(path: audio_path, title: "Dérive in D dorian",
        description: "Two sounds, 2′04″.", tags: [ "drone" ], sharing: "private")

      sent = fake.requests.last
      assert_equal [ "POST", "/tracks" ], [ sent.verb, sent.path ]
      assert_equal "OAuth #{access_token}", sent.headers["authorization"]
      assert_equal({ "track[title]" => "Dérive in D dorian", "track[description]" => "Two sounds, 2′04″.",
                     "track[tag_list]" => "drone", "track[genre]" => "Ambient", "track[sharing]" => "private",
                     "track[downloadable]" => "false" }, sent.fields)
      assert_equal AUDIO, sent.files["track[asset_data]"].body
      assert_equal [ "track.wav", "audio/wav" ], sent.files["track[asset_data]"].to_h.values_at(:filename, :content_type)

      assert_equal [ "soundcloud:tracks:1", "https://soundcloud.com/fake-artist/track-1" ], [ track.urn, track.permalink_url ]
    end
  end

  test "sends an MP3 under its own name and type" do
    with_fake_soundcloud do |fake|
      mp3 = Tempfile.create([ "piece", ".mp3" ], binmode: true).tap { |file| file.write(AUDIO) && file.close }

      Soundcloud::Client.new(access_token: fake.issue_tokens[:access_token])
        .create_track(path: mp3.path, title: "Drift", description: "Two sounds.", tags: [], sharing: "private")

      sent = fake.requests.last.files["track[asset_data]"]
      assert_equal [ "track.mp3", "audio/mpeg", AUDIO ], [ sent.filename, sent.content_type, sent.body ]
    ensure
      File.delete(mp3.path) if mp3
    end
  end

  test "sends a public track only when asked for one" do
    with_fake_soundcloud do |fake|
      create_track fake, sharing: "public"
      assert_equal "public", fake.requests.last.fields["track[sharing]"]

      create_track fake, sharing: nil
      assert_equal "private", fake.requests.last.fields["track[sharing]"]
    end
  end

  test "tells its block how much has left as the file goes out" do
    with_fake_soundcloud do |fake|
      sent = []
      Soundcloud::Client.new(access_token: fake.issue_tokens[:access_token])
        .create_track(path: audio_path, title: "Drift", description: "", tags: [], sharing: "private") { |bytes| sent << bytes }

      assert_operator sent.size, :>, 2
      assert_equal sent.sort, sent
      assert_operator sent.first, :<, AUDIO.bytesize
      assert_equal fake.requests.last.headers["content-length"].to_i, sent.last
    end
  end

  test "quotes a tag of several words and drops a quote inside a tag" do
    with_fake_soundcloud do |fake|
      create_track fake, tags: [ "drone", "tape loop" ]
      assert_equal 'drone "tape loop"', fake.requests.last.fields["track[tag_list]"]

      create_track fake, tags: [ '12" dub', 'lo"fi' ]
      assert_equal '"12 dub" lofi', fake.requests.last.fields["track[tag_list]"]
    end
  end

  test "sets a track's cover, saying again that it is private and not downloadable" do
    with_fake_soundcloud do |fake|
      client = Soundcloud::Client.new(access_token: fake.issue_tokens[:access_token])
      track = client.create_track(path: audio_path, title: "Drift", description: "", tags: [], sharing: "private")
      client.set_cover(urn: track.urn, image: JPEG, sharing: "private")

      sent = fake.requests.last
      assert_equal [ "PUT", "/tracks/soundcloud:tracks:1" ], [ sent.verb, sent.path ]
      assert_equal({ "track[sharing]" => "private", "track[downloadable]" => "false" }, sent.fields)
      assert_equal JPEG, sent.files["track[artwork_data]"].body
      assert_equal "image/jpeg", sent.files["track[artwork_data]"].content_type

      assert_equal [ "private", false ], fake.tracks.last.values_at(:sharing, :downloadable)
      assert_predicate fake.tracks.last[:artwork_url], :present?
    end
  end

  test "raises what SoundCloud refuses with its status and its message" do
    with_fake_soundcloud do |fake|
      fake.refuse :track, 422, "The title is too long."
      refused = assert_raises(Soundcloud::Refused) { create_track fake }
      assert_equal [ 422, "The title is too long." ], [ refused.status, refused.message ]

      fake.refuse :track, 500, nil
      refused = assert_raises(Soundcloud::Refused) { create_track fake }
      assert_equal [ 500, "SoundCloud answered with status 500." ], [ refused.status, refused.message ]
    end
  end

  test "never repeats the access token or the app's secret, should SoundCloud repeat them" do
    with_fake_soundcloud(client_secret: "s3cret-of-the-app") do |fake|
      access_token = fake.issue_tokens[:access_token]
      fake.refuse :me, 429, "Too many requests from #{access_token} of s3cret-of-the-app."

      refused = assert_raises(Soundcloud::Refused) { Soundcloud::Client.new(access_token: access_token).me }
      assert_equal "Too many requests from [secret] of [secret].", refused.message
    end
  end

  test "is unauthorized when SoundCloud answers 401" do
    with_fake_soundcloud do |fake|
      fake.refuse :track, 401, "The token has expired."
      assert_raises(Soundcloud::Unauthorized) { create_track fake }

      assert_raises(Soundcloud::Unauthorized) { Soundcloud::Client.new(access_token: "made-up").me }
    end
  end

  test "tells a connection cut off after the request left from never reaching SoundCloud" do
    with_fake_soundcloud do |fake|
      fake.hang_up_on :track
      assert_predicate assert_raises(Soundcloud::Unreachable) { create_track fake }, :cut_off?

      fake.stop
      assert_not_predicate assert_raises(Soundcloud::Unreachable) { create_track fake }, :cut_off?
    end
  end

  private
    def create_track(fake, tags: [ "drone" ], sharing: "private")
      Soundcloud::Client.new(access_token: fake.issue_tokens[:access_token])
        .create_track(path: audio_path, title: "Drift", description: "Two sounds.", tags: tags, sharing: sharing)
    end

    # The piece as the server stages it: a file on disk.
    def audio_path
      @audio ||= Tempfile.create([ "piece", ".wav" ], binmode: true).tap do |file|
        file.write AUDIO
        file.close
      end
      @audio.path
    end

    # The code SoundCloud hands back once the owner has approved.
    def approved_code
      authorize_url = Soundcloud::Client.new.authorize_url(redirect_uri: REDIRECT_URI, state: "a-state", verifier: VERIFIER)
      URI.decode_www_form(URI(approve_on_soundcloud(authorize_url)).query).to_h.fetch("code")
    end
end
