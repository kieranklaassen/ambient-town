require "test_helper"
require "test_helpers/soundcloud_upload_test_helper"

class SoundcloudUploadJobTest < ActiveJob::TestCase
  include SoundcloudUploadTestHelper

  LOOK_FIRST = "The upload was cut off. Look on SoundCloud for the track before sending it again."

  setup { @user = users(:owner) }

  test "sends the staged audio and the text as a private track, and ends done with its link" do
    with_fake_soundcloud do |fake|
      connection = connect_to(fake)
      upload = stage_upload

      SoundcloudUploadJob.perform_now(upload)

      sent = fake.requests.sole
      assert_equal [ "POST", "/tracks" ], [ sent.verb, sent.path ]
      assert_equal "OAuth #{connection.access_token}", sent.headers["authorization"]
      assert_equal AUDIO, sent.files["track[asset_data]"].body
      assert_equal({ "track[title]" => "Drift in D dorian", "track[description]" => "Two sounds, 2′04″.",
                     "track[tag_list]" => %(ambient "tape loop"), "track[genre]" => "Ambient",
                     "track[sharing]" => "private", "track[downloadable]" => "false" }, sent.fields)

      upload.reload
      assert_equal "done", upload.status
      assert_equal [ "soundcloud:tracks:1", "https://soundcloud.com/fake-artist/track-1" ], [ upload.urn, upload.permalink_url ]
      assert_equal "none", upload.cover_status
      assert_nil upload.error
      assert_not File.exist?(upload.staged_path)
    end
  end

  test "sends a public track when the upload was made public" do
    with_fake_soundcloud do |fake|
      connect_to(fake)

      SoundcloudUploadJob.perform_now(stage_upload(sharing: "public"))

      assert_equal({ sharing: "public", downloadable: false }, fake.tracks.sole.slice(:sharing, :downloadable))
    end
  end

  test "refreshes a sign-in that has run out before sending" do
    with_fake_soundcloud do |fake|
      connect_to(fake, expires_at: 1.second.ago)
      upload = stage_upload

      SoundcloudUploadJob.perform_now(upload)

      assert_equal [ "/oauth/token", "/tracks" ], fake.requests.map(&:path)
      assert_equal "done", upload.reload.status
    end
  end

  test "sets the cover in a second request that repeats the sharing, and says it is attached" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload(cover: true, sharing: "private")
      assert_equal "pending", upload.cover_status

      SoundcloudUploadJob.perform_now(upload)

      track, cover = fake.requests
      assert_empty track.files.except("track[asset_data]")
      assert_equal [ "PUT", "/tracks/soundcloud:tracks:1" ], [ cover.verb, cover.path ]
      assert_equal JPEG, cover.files["track[artwork_data]"].body
      assert_equal({ "track[sharing]" => "private", "track[downloadable]" => "false" }, cover.fields)
      assert_equal({ sharing: "private", downloadable: false }, fake.tracks.sole.slice(:sharing, :downloadable))

      upload.reload
      assert_equal [ "done", "attached" ], [ upload.status, upload.cover_status ]
    end
  end

  test "a refused cover costs only the cover" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload(cover: true)
      fake.refuse :cover, 403, "Artwork is only for PRO users."

      SoundcloudUploadJob.perform_now(upload)

      upload.reload
      assert_equal [ "done", "skipped" ], [ upload.status, upload.cover_status ]
      assert_equal "https://soundcloud.com/fake-artist/track-1", upload.permalink_url
      assert_nil upload.error
      assert_not File.exist?(upload.staged_path)
    end
  end

  test "a cover request that is cut off costs only the cover" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload(cover: true)
      fake.hang_up_on :cover

      SoundcloudUploadJob.perform_now(upload)

      assert_equal [ "done", "skipped" ], [ upload.reload.status, upload.cover_status ]
    end
  end

  test "a track SoundCloud refuses ends failed with its message and keeps the audio" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload
      fake.refuse :track, 422, "You have used all of your upload time."

      SoundcloudUploadJob.perform_now(upload)

      upload.reload
      assert_equal [ "failed", "You have used all of your upload time." ], [ upload.status, upload.error ]
      assert_nil upload.permalink_url
      assert_equal AUDIO, File.binread(upload.staged_path)
      assert_predicate upload, :can_retry?
      assert_empty fake.tracks
    end
  end

  test "a sign-in SoundCloud no longer takes ends failed, asks for a reconnect and keeps the audio" do
    with_fake_soundcloud do |fake|
      connection = connect_to(fake)
      upload = stage_upload
      fake.refuse :track, 401, "A valid access token is required."

      SoundcloudUploadJob.perform_now(upload)

      upload.reload
      assert_equal [ "failed", "SoundCloud no longer accepts the sign-in. Connect again, then send it again." ],
        [ upload.status, upload.error ]
      assert_predicate connection.reload, :needs_reconnect?
      assert_equal AUDIO, File.binread(upload.staged_path)
    end
  end

  test "with the account disconnected it ends failed and asks to connect again" do
    with_fake_soundcloud do |fake|
      upload = stage_upload

      SoundcloudUploadJob.perform_now(upload)

      assert_equal [ "failed", "SoundCloud no longer accepts the sign-in. Connect again, then send it again." ],
        [ upload.reload.status, upload.error ]
      assert_empty fake.requests
    end
  end

  test "a hang-up during the track post ends interrupted, since the track may be there" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload
      fake.hang_up_on :track

      SoundcloudUploadJob.perform_now(upload)

      upload.reload
      assert_equal [ "interrupted", LOOK_FIRST ], [ upload.status, upload.error ]
      assert_equal AUDIO, File.binread(upload.staged_path)
    end
  end

  test "a server error on the track post ends interrupted, since the track may be there" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload
      fake.refuse :track, 503, "Service unavailable."

      SoundcloudUploadJob.perform_now(upload)

      assert_equal [ "interrupted", LOOK_FIRST ], [ upload.reload.status, upload.error ]
    end
  end

  test "SoundCloud out of reach before a byte left ends failed" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload

      # A port nothing listens on.
      with_soundcloud(api_base: "http://127.0.0.1:1") { SoundcloudUploadJob.perform_now(upload) }

      assert_equal [ "failed", "SoundCloud could not be reached." ], [ upload.reload.status, upload.error ]
      assert_predicate upload, :can_retry?
    end
  end

  test "a refresh SoundCloud cannot answer ends failed: nothing was sent" do
    with_fake_soundcloud do |fake|
      connect_to(fake, expires_at: 1.second.ago)
      upload = stage_upload
      fake.hang_up_on :token

      SoundcloudUploadJob.perform_now(upload)

      assert_equal [ "failed", "The connection to SoundCloud was cut off." ], [ upload.reload.status, upload.error ]
      assert_equal [ "/oauth/token" ], fake.requests.map(&:path)
    end
  end

  test "a refresh answered with a yes that holds no tokens ends failed: nothing was sent" do
    with_fake_soundcloud do |fake|
      connect_to(fake, expires_at: 1.second.ago)
      upload = stage_upload
      fake.refuse :token, 200, "Down for maintenance."

      SoundcloudUploadJob.perform_now(upload)

      assert_equal [ "failed", "SoundCloud's answer to the sign-in could not be read." ], [ upload.reload.status, upload.error ]
      assert_predicate upload, :can_retry?
      assert_equal [ "/oauth/token" ], fake.requests.map(&:path)
    end
  end

  test "anything else going wrong ends interrupted" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload
      File.delete(upload.staged_path)

      SoundcloudUploadJob.perform_now(upload)

      assert_equal [ "interrupted", LOOK_FIRST ], [ upload.reload.status, upload.error ]
    end
  end

  test "an upload already being sent is posted by no second job, and ends interrupted" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload
      assert upload.claim

      SoundcloudUploadJob.perform_now(upload)

      assert_empty fake.requests
      assert_equal [ "interrupted", LOOK_FIRST ], [ upload.reload.status, upload.error ]
    end
  end

  test "a job that stops after SoundCloud made the track leaves no way to make a second" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload(cover: true)
      # The track is made and kept, and then the job is gone: the cover is never asked for.
      assert upload.claim
      upload.made Soundcloud::Client.new(access_token: @user.soundcloud_connection.access_token)
        .create_track(path: upload.staged_path, title: upload.title, description: upload.description, tags: upload.tags, sharing: upload.sharing)

      SoundcloudUploadJob.perform_now(upload)

      upload.reload
      assert_equal [ "done", "skipped", "https://soundcloud.com/fake-artist/track-1" ], [ upload.status, upload.cover_status, upload.permalink_url ]
      assert_not_predicate upload, :can_retry?
      assert_equal 1, fake.tracks.size
    end
  end

  test "a failure after SoundCloud made the track ends done, not cut off" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload
      # Saying it is done fails the first time, as when the database is busy.
      tries = 0
      upload.define_singleton_method(:complete) do |cover_status|
        raise ActiveRecord::StatementTimeout, "database is locked" if (tries += 1) == 1
        super(cover_status)
      end

      SoundcloudUploadJob.perform_now(upload)

      upload.reload
      assert_equal [ "done", "none", "https://soundcloud.com/fake-artist/track-1" ], [ upload.status, upload.cover_status, upload.permalink_url ]
      assert_not_predicate upload, :can_retry?
      assert_equal 1, fake.tracks.size
    end
  end

  test "an upload that is done is left alone" do
    with_fake_soundcloud do |fake|
      connect_to(fake)
      upload = stage_upload
      SoundcloudUploadJob.perform_now(upload)

      SoundcloudUploadJob.perform_now(upload)

      assert_equal 1, fake.tracks.size
      assert_equal "done", upload.reload.status
    end
  end

  test "nothing of the sign-in is written to the log" do
    with_fake_soundcloud do |fake|
      connection = connect_to(fake)
      upload = stage_upload(cover: true)

      log = logged { SoundcloudUploadJob.perform_now(upload) }

      assert_match "SoundcloudUploadJob", log
      assert_no_match Regexp.union(connection.access_token, connection.refresh_token), log
    end
  end

  private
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
