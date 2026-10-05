require "test_helper"
require "test_helpers/soundcloud_upload_test_helper"

class Soundcloud::UploadsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper
  include SoundcloudUploadTestHelper

  # A slice of audio goes as raw bytes.
  OCTETS = { "CONTENT_TYPE" => "application/octet-stream" }.freeze

  CONNECT = "Connect to SoundCloud before uploading."
  RUNNING = "An upload is already running. Wait for it to end."
  STOPPED = "The transfer stopped before the server had the whole piece. Press Upload to send it again."
  CUT_OFF = "The upload was cut off. Look on SoundCloud for the track before sending it again."
  GONE = "The server no longer has this piece's audio. Press Upload to send it again."

  setup do
    @user = users(:owner)
    sign_in_as(@user)
  end

  test "signed out, everything says so as JSON and nothing is kept" do
    sign_out

    post soundcloud_uploads_path, params: form
    assert_response :unauthorized
    assert_equal "Sign in to upload to SoundCloud.", response.parsed_body["error"]

    put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO, headers: OCTETS
    assert_response :unauthorized

    get soundcloud_upload_path(UID)
    assert_response :unauthorized

    post retry_soundcloud_upload_path(UID), params: text, as: :json
    assert_response :unauthorized
    assert_equal 0, SoundcloudUpload.count
  end

  test "create with a cover begins an upload that is receiving" do
    with_fake_soundcloud do |fake|
      connect_to(fake)

      assert_difference -> { SoundcloudUpload.where(user: @user).count }, +1 do
        post soundcloud_uploads_path, params: form(cover: jpeg)
      end

      assert_response :created
      assert_equal({ "uid" => UID, "status" => "receiving", "title" => "Drift in D dorian", "description" => "Two sounds, 2′04″.",
                     "tags" => [ "ambient", "tape loop" ], "sharing" => "public", "byte_size" => 40_000, "bytes_received" => 0,
                     "duration" => 124.5, "permalink_url" => nil, "cover" => "pending", "error" => nil, "can_retry" => false,
                     "username" => "fake-artist" }, response.parsed_body)
      assert_equal JPEG, SoundcloudUpload.sole.cover.download
      assert_empty fake.requests
    end
  end

  test "create with no sharing given is private, and with no cover says there is none" do
    with_fake_soundcloud do |fake|
      connect_to(fake)

      post soundcloud_uploads_path, params: form.except(:sharing)

      assert_response :created
      assert_equal [ "private", "none" ], response.parsed_body.values_at("sharing", "cover")
      assert_equal "private", SoundcloudUpload.sole.sharing
    end
  end

  test "create is refused until an account is connected that SoundCloud still accepts" do
    with_fake_soundcloud do |fake|
      post soundcloud_uploads_path, params: form
      assert_response :unprocessable_entity
      assert_equal CONNECT, response.parsed_body["error"]

      connect_to(fake).require_reconnect
      post soundcloud_uploads_path, params: form
      assert_response :unprocessable_entity
      assert_equal CONNECT, response.parsed_body["error"]

      assert_equal 0, SoundcloudUpload.count
    end
  end

  test "create refuses what is over a limit, naming the field" do
    with_fake_soundcloud do |fake|
      connect_to(fake)

      { { title: "t" * 101 } => "Title is too long (maximum is 100 characters)",
        { tags: Array.new(13) { |n| "tag #{n}" } } => "Tags can be 12 at most",
        { byte_size: 500.megabytes + 1 } => "Byte size must be a number of bytes up to 500 MB",
        { content_type: "text/plain" } => "Content type must be audio/wav or audio/mpeg",
        { uid: "../etc" } => "Uid is not an upload's id",
        { cover: Rack::Test::UploadedFile.new(StringIO.new("words"), "text/plain", original_filename: "cover.jpg") } => "Cover must be a JPEG"
      }.each do |fields, sentence|
        post soundcloud_uploads_path, params: form(**fields)

        assert_response :unprocessable_entity
        assert_equal sentence, response.parsed_body["error"]
      end

      assert_equal 0, SoundcloudUpload.count
    end
  end

  test "create with the same uid twice answers with the one upload" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      post soundcloud_uploads_path, params: form
      put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: OCTETS

      assert_no_difference -> { SoundcloudUpload.count } do
        post soundcloud_uploads_path, params: form(title: "Another title")
      end

      assert_response :ok
      assert_equal [ UID, "Drift in D dorian", 25_000 ], response.parsed_body.values_at("uid", "title", "bytes_received")
    end
  end

  test "create is refused while another upload is queued or sending" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      running = stage_upload

      [ -> { }, -> { running.claim } ].each do |move_on|
        move_on.call
        post soundcloud_uploads_path, params: form(uid: OTHER_UID)

        assert_response :conflict
        assert_equal RUNNING, response.parsed_body["error"]
      end

      assert_equal [ "sending", 1 ], [ running.reload.status, SoundcloudUpload.count ]
      assert_equal AUDIO, File.binread(running.staged_path)
    end
  end

  test "an upload still taking audio makes way for a new one, and takes no more audio" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      post soundcloud_uploads_path, params: form
      put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: OCTETS
      partial = SoundcloudUpload.sole.staged_path

      post soundcloud_uploads_path, params: form(uid: OTHER_UID)
      assert_response :created
      assert_not File.exist?(partial)

      get soundcloud_upload_path(UID)
      assert_equal [ "failed", "Another upload took its place.", false ], response.parsed_body.values_at("status", "error", "can_retry")

      put audio_soundcloud_upload_path(UID, offset: 25_000), params: AUDIO[25_000..], headers: OCTETS
      assert_response :conflict
      assert_equal "This upload is no longer taking audio. Press Upload to send the piece again.", response.parsed_body["error"]
      assert_no_enqueued_jobs
    end
  end

  test "an MP3 goes the whole way under its own name and type" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      post soundcloud_uploads_path, params: form(content_type: "audio/mpeg")
      assert_response :created

      perform_enqueued_jobs do
        put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO, headers: OCTETS
      end

      sent = fake.requests.find { |request| request.path == "/tracks" }.files["track[asset_data]"]
      assert_equal [ "track.mp3", "audio/mpeg", AUDIO ], [ sent.filename, sent.content_type, sent.body ]
      get soundcloud_upload_path(UID)
      assert_equal "done", response.parsed_body["status"]
    end
  end

  test "an upload whose transfer stopped reads failed, cannot be sent again, and gives way to a new one" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      post soundcloud_uploads_path, params: form
      put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: OCTETS
      partial = SoundcloudUpload.sole.staged_path
      assert File.exist?(partial)

      travel 121.seconds
      get soundcloud_upload_path(UID)
      assert_equal [ "failed", STOPPED, false ], response.parsed_body.values_at("status", "error", "can_retry")

      post soundcloud_uploads_path, params: form(uid: OTHER_UID)
      assert_response :created
      assert_not File.exist?(partial)
    end
  end

  test "an upload left sending for half an hour reads interrupted, blocks nothing, and can be sent again" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      stage_upload.claim
      clear_enqueued_jobs

      travel 31.minutes
      get soundcloud_upload_path(UID)
      assert_equal [ "interrupted", CUT_OFF, true ], response.parsed_body.values_at("status", "error", "can_retry")

      assert_enqueued_jobs 1, only: SoundcloudUploadJob do
        post retry_soundcloud_upload_path(UID), params: text, as: :json
      end
      assert_response :ok
      assert_equal [ "queued", nil ], response.parsed_body.values_at("status", "error")
    end
  end

  test "an upload left sending for half an hour gives way to a new one" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      stage_upload.claim

      travel 31.minutes
      post soundcloud_uploads_path, params: form(uid: OTHER_UID)

      assert_response :created
    end
  end

  test "slices put in order make the staged file, and the last one queues the upload once" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      post soundcloud_uploads_path, params: form

      assert_no_enqueued_jobs do
        put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: OCTETS
      end
      assert_response :ok
      assert_equal [ "receiving", 25_000 ], response.parsed_body.values_at("status", "bytes_received")

      assert_enqueued_jobs 1, only: SoundcloudUploadJob do
        put audio_soundcloud_upload_path(UID, offset: 25_000), params: AUDIO[25_000..], headers: OCTETS
      end
      assert_response :ok
      assert_equal [ "queued", 40_000 ], response.parsed_body.values_at("status", "bytes_received")
      assert_equal AUDIO, File.binread(SoundcloudUpload.sole.staged_path)
    end
  end

  test "a slice sent a second time is answered as if written, and changes nothing" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      post soundcloud_uploads_path, params: form
      put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: OCTETS

      put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: OCTETS
      assert_response :ok
      assert_equal [ "receiving", 25_000 ], response.parsed_body.values_at("status", "bytes_received")
      assert_equal AUDIO[0, 25_000], File.binread(SoundcloudUpload.sole.staged_path)

      put audio_soundcloud_upload_path(UID, offset: 25_000), params: AUDIO[25_000..], headers: OCTETS
      assert_no_enqueued_jobs only: SoundcloudUploadJob do
        put audio_soundcloud_upload_path(UID, offset: 25_000), params: AUDIO[25_000..], headers: OCTETS
      end
      assert_response :ok
      assert_equal [ "queued", 40_000 ], response.parsed_body.values_at("status", "bytes_received")
      assert_equal AUDIO, File.binread(SoundcloudUpload.sole.staged_path)
    end
  end

  test "a slice at another offset than the next is refused with the bytes the server has" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      post soundcloud_uploads_path, params: form
      put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: OCTETS

      [ 30_000, 20_000 ].each do |offset|
        put audio_soundcloud_upload_path(UID, offset: offset), params: AUDIO[offset, 10_000], headers: OCTETS

        assert_response :conflict
        assert_equal({ "error" => "The server has 25000 bytes of this upload. Carry on from there.", "bytes_received" => 25_000 },
          response.parsed_body)
      end

      assert_equal AUDIO[0, 25_000], File.binread(SoundcloudUpload.sole.staged_path)
    end
  end

  test "a slice running past the declared size is refused" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      post soundcloud_uploads_path, params: form
      put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: OCTETS

      assert_no_enqueued_jobs do
        put audio_soundcloud_upload_path(UID, offset: 25_000), params: AUDIO[25_000..] + "more", headers: OCTETS
      end

      assert_response :unprocessable_entity
      assert_equal "That is more audio than this upload was created for.", response.parsed_body["error"]
      assert_equal [ "receiving", 25_000 ], [ SoundcloudUpload.sole.status, SoundcloudUpload.sole.bytes_received ]
    end
  end

  test "a slice for an upload that is no longer the account's latest is refused" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      post soundcloud_uploads_path, params: form
      put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: OCTETS
      travel 121.seconds
      post soundcloud_uploads_path, params: form(uid: OTHER_UID)

      put audio_soundcloud_upload_path(UID, offset: 25_000), params: AUDIO[25_000..], headers: OCTETS

      assert_response :conflict
      assert_equal({ "error" => "This upload is no longer taking audio. Press Upload to send the piece again." }, response.parsed_body)
      assert_no_enqueued_jobs
    end
  end

  test "the whole way: created, put in slices, sent by the job, and read back done with its link" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      post soundcloud_uploads_path, params: form(cover: jpeg, sharing: "private")
      put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: OCTETS

      perform_enqueued_jobs do
        put audio_soundcloud_upload_path(UID, offset: 25_000), params: AUDIO[25_000..], headers: OCTETS
      end

      get soundcloud_upload_path(UID)
      assert_response :success
      assert_equal [ "done", "https://soundcloud.com/fake-artist/track-1", "attached", nil, false ],
        response.parsed_body.values_at("status", "permalink_url", "cover", "error", "can_retry")
      assert_equal AUDIO, fake.requests.first.files["track[asset_data]"].body
      assert_equal({ title: "Drift in D dorian", tag_list: %(ambient "tape loop"), sharing: "private", downloadable: false },
        fake.tracks.sole.slice(:title, :tag_list, :sharing, :downloadable))
    end
  end

  # The desktop app is no page of this site: it has no cookie, no page token and no early access
  # cookie, and sends the token it was handed at /device (DevicesController).
  test "the desktop app's sign-in goes the whole way, behind the early access password and the forgery check" do
    sign_out
    post device_path, params: { email_address: @user.email_address, password: "password" }, as: :json
    device = { "Authorization" => "Bearer #{response.parsed_body["token"]}" }
    cookies.delete :session_id

    with_fake_soundcloud do |fake|
      connect_to(fake)

      with_early_access do
        with_forgery_protection do
          get soundcloud_connection_path, headers: device
          assert_response :success
          assert_equal [ true, "fake-artist", nil ],
            [ response.parsed_body["configured"], response.parsed_body.dig("connection", "username"), response.parsed_body["upload"] ]

          post soundcloud_uploads_path, params: form(cover: jpeg, sharing: "private"), headers: device
          assert_response :created
          put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO[0, 25_000], headers: device.merge(OCTETS)
          assert_response :success
          assert_equal 25_000, response.parsed_body["bytes_received"]

          perform_enqueued_jobs do
            put audio_soundcloud_upload_path(UID, offset: 25_000), params: AUDIO[25_000..], headers: device.merge(OCTETS)
          end

          get soundcloud_upload_path(UID), headers: device
          assert_response :success
          assert_equal [ "done", "https://soundcloud.com/fake-artist/track-1", "attached" ],
            response.parsed_body.values_at("status", "permalink_url", "cover")

          # Without the token the password stands in front, and a token that is none is a signed-out device.
          get soundcloud_upload_path(UID), headers: { "Accept" => "application/json" }
          assert_response :forbidden
          get soundcloud_upload_path(UID), headers: { "Authorization" => "Bearer nonsense", "Accept" => "application/json" }
          assert_response :unauthorized
        end
      end

      assert_equal AUDIO, fake.requests.first.files["track[asset_data]"].body
      assert_equal @user, SoundcloudUpload.sole.user
    end
  end

  test "show cannot reach another account's upload, or one that is not there" do
    create_upload(user: users(:other))

    get soundcloud_upload_path(UID)
    assert_response :not_found
    assert_equal "That upload is not in your account.", response.parsed_body["error"]

    put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO, headers: OCTETS
    assert_response :not_found

    post retry_soundcloud_upload_path(UID), params: text, as: :json
    assert_response :not_found
  end

  test "retry sends a refused upload again with the text as it is now, and it ends done" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      fake.refuse :track, 422, "The title is taken."
      perform_enqueued_jobs { stage_upload }

      get soundcloud_upload_path(UID)
      assert_equal [ "failed", "The title is taken.", true ], response.parsed_body.values_at("status", "error", "can_retry")

      perform_enqueued_jobs do
        post retry_soundcloud_upload_path(UID), params: text(title: "Drift, again", sharing: "public"), as: :json
      end
      assert_response :ok
      assert_equal "Drift, again", response.parsed_body["title"]

      get soundcloud_upload_path(UID)
      assert_equal [ "done", "Drift, again", "public", nil, "https://soundcloud.com/fake-artist/track-1" ],
        response.parsed_body.values_at("status", "title", "sharing", "error", "permalink_url")
      assert_equal({ title: "Drift, again", description: "Quieter.", tag_list: "drone", sharing: "public" },
        fake.tracks.sole.slice(:title, :description, :tag_list, :sharing))
      assert_equal AUDIO, fake.requests.last.files["track[asset_data]"].body
    end
  end

  test "retry with text over a limit is refused naming the field, and sends nothing" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      stage_upload.fail_with "The title is taken."
      clear_enqueued_jobs

      assert_no_enqueued_jobs do
        post retry_soundcloud_upload_path(UID), params: text(title: "t" * 101), as: :json
      end

      assert_response :unprocessable_entity
      assert_equal "Title is too long (maximum is 100 characters)", response.parsed_body["error"]
      assert_equal [ "failed", "Drift in D dorian" ], [ SoundcloudUpload.sole.status, SoundcloudUpload.sole.title ]
    end
  end

  test "retry is refused for an upload that is done, or still running" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload

      post retry_soundcloud_upload_path(UID), params: text, as: :json
      assert_response :conflict
      assert_equal "This upload cannot be sent again.", response.parsed_body["error"]

      perform_enqueued_jobs
      assert_equal "done", upload.reload.status

      assert_no_enqueued_jobs do
        post retry_soundcloud_upload_path(UID), params: text, as: :json
      end
      assert_response :conflict
      assert_equal "This upload cannot be sent again.", response.parsed_body["error"]
      assert_equal 1, fake.tracks.size
    end
  end

  test "retry is refused once the staged audio is gone" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload.tap { |staged| staged.fail_with "The title is taken." }
      clear_enqueued_jobs
      upload.remove_staged_audio

      assert_no_enqueued_jobs do
        post retry_soundcloud_upload_path(UID), params: text, as: :json
      end

      assert_response :conflict
      assert_equal GONE, response.parsed_body["error"]
    end
  end

  test "retry on an upload two days old is refused, and its audio is removed" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload.tap { |staged| staged.fail_with "The title is taken." }
      clear_enqueued_jobs

      travel 2.days
      get soundcloud_upload_path(UID)
      assert_equal [ "failed", false ], response.parsed_body.values_at("status", "can_retry")
      assert File.exist?(upload.staged_path)

      assert_no_enqueued_jobs do
        post retry_soundcloud_upload_path(UID), params: text, as: :json
      end

      assert_response :conflict
      assert_equal GONE, response.parsed_body["error"]
      assert_not File.exist?(upload.staged_path)
    end
  end

  test "a new upload takes the place of a failed one's audio, which can then not be sent again" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      earlier = stage_upload.tap { |staged| staged.fail_with "The title is taken." }
      clear_enqueued_jobs

      post soundcloud_uploads_path, params: form(uid: OTHER_UID)
      assert_response :created
      assert_not File.exist?(earlier.staged_path)

      get soundcloud_upload_path(UID)
      assert_equal [ "failed", false ], response.parsed_body.values_at("status", "can_retry")

      post retry_soundcloud_upload_path(UID), params: text, as: :json
      assert_response :conflict
      assert_equal GONE, response.parsed_body["error"]
    end
  end

  test "no answer has a key named like a token, or holds the sign-in" do
    with_fake_soundcloud do |fake|
      connection = connect_to(fake)
      fake.refuse :track, 422, "The title is taken."
      answers = []

      post soundcloud_uploads_path, params: form(cover: jpeg)
      answers << response.body
      perform_enqueued_jobs { put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO, headers: OCTETS }
      answers << response.body
      perform_enqueued_jobs { post retry_soundcloud_upload_path(UID), params: text, as: :json }
      answers << response.body
      get soundcloud_upload_path(UID)
      answers << response.body

      assert_equal "done", response.parsed_body["status"]
      answers.each do |answer|
        assert_empty JSON.parse(answer).keys.grep(/token|secret|code|verifier|state/)
        assert_no_match Regexp.union(connection.access_token, connection.refresh_token), answer
      end
    end
  end

  test "with auto-login on, a tunnel's visitor is refused" do
    with_auto_login do
      host! "quiet-river.trycloudflare.com"

      post soundcloud_uploads_path, params: form, env: { "REMOTE_ADDR" => "127.0.0.1" }
      assert_response :forbidden
      assert_equal "While auto-login is on, SoundCloud is only available at localhost.", response.parsed_body["error"]

      put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO, headers: OCTETS, env: { "REMOTE_ADDR" => "127.0.0.1" }
      assert_response :forbidden

      # A forwarded host is the visitor's to write: saying localhost in one opens nothing.
      post soundcloud_uploads_path, params: form, headers: { "X-Forwarded-Host" => "localhost" }, env: { "REMOTE_ADDR" => "127.0.0.1" }
      assert_response :forbidden
      assert_equal 0, SoundcloudUpload.count
    end
  end

  test "a stale page is told to reload, the slice of audio included" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      create_upload

      with_forgery_protection do
        put audio_soundcloud_upload_path(UID, offset: 0), params: AUDIO, headers: OCTETS
        assert_response :unprocessable_entity
        assert_match "Reload", response.parsed_body["error"]

        post soundcloud_uploads_path, params: form(uid: OTHER_UID)
        assert_response :unprocessable_entity
        assert_match "Reload", response.parsed_body["error"]
      end

      assert_equal [ 1, 0 ], [ SoundcloudUpload.count, SoundcloudUpload.sole.bytes_received ]
    end
  end

  private
    # The small form the page creates an upload with.
    def form(**fields)
      { uid: UID, title: "Drift in D dorian", description: "Two sounds, 2′04″.", tags: [ "ambient", "tape loop" ],
        sharing: "public", byte_size: AUDIO.bytesize, content_type: "audio/wav", duration: 124.5 }.merge(fields)
    end

    # What Send again carries: the text and the sharing the panel holds now.
    def text(**fields)
      { title: "Drift in D dorian", description: "Quieter.", tags: [ "drone" ], sharing: "private" }.merge(fields)
    end

    def jpeg
      Rack::Test::UploadedFile.new(StringIO.new(JPEG), "image/jpeg", true, original_filename: "cover.jpg")
    end

    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
