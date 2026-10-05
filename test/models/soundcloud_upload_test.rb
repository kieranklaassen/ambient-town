require "test_helper"
require "test_helpers/soundcloud_upload_test_helper"

class SoundcloudUploadTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include SoundcloudUploadTestHelper

  STOPPED = "The transfer stopped before the server had the whole piece. Press Upload to send it again."
  CUT_OFF = "The upload was cut off. Look on SoundCloud for the track before sending it again."

  setup { @user = users(:owner) }

  test "begins receiving, private, with no cover and nothing held" do
    upload = create_upload

    assert_equal [ "receiving", "private", "none", 0 ], [ upload.status, upload.sharing, upload.cover_status, upload.bytes_received ]
    assert_predicate upload, :active?
    assert_not_predicate upload, :can_retry?
  end

  test "a cover sent along is still to come" do
    assert_equal "pending", create_upload(cover: true).cover_status
  end

  test "needs a uid of the page's making, used once per account" do
    assert_equal [ "Uid is not an upload's id" ], errors_with(uid: "../etc")
    assert_equal [ "Uid is not an upload's id" ], errors_with(uid: "short")
    assert_equal [ "Uid is not an upload's id" ], errors_with(uid: "a" * 65)

    create_upload
    assert_equal [ "Uid has already been taken" ], errors_with(uid: UID)
    assert_empty errors_with(uid: UID, user: users(:other))
  end

  test "keeps the text to SoundCloud's limits, naming the field" do
    assert_empty errors_with(title: "t" * 100, description: "d" * 4000, tags: Array.new(12) { |n| "tag #{n}".ljust(30, "g") })

    assert_equal [ "Title can't be blank" ], errors_with(title: " ")
    assert_equal [ "Title is too long (maximum is 100 characters)" ], errors_with(title: "t" * 101)
    assert_equal [ "Description is too long (maximum is 4000 characters)" ], errors_with(description: "d" * 4001)
    assert_equal [ "Tags can be 12 at most" ], errors_with(tags: Array.new(13) { |n| "tag #{n}" })
    assert_equal [ "Tags can each be 30 characters at most" ], errors_with(tags: [ "g" * 31 ])
    assert_equal [ "Sharing must be private or public" ], errors_with(sharing: "friends")
  end

  test "a line break in the description is one character, however the form that carried it wrote it" do
    lines = Array.new(10) { "d" * 399 }
    # The panel counts 4,000 here: ten lines of 399 and the ten breaks after them.
    panel = lines.map { |line| "#{line}\n" }.join
    # A form writes each break as a carriage return and a line feed.
    upload = create_upload(description: panel.gsub("\n", "\r\n"))

    assert_equal panel, upload.description
    assert_equal [ "Description is too long (maximum is 4000 characters)" ], errors_with(uid: OTHER_UID, description: "#{panel}d")
  end

  test "a piece may go up with no description" do
    assert_equal "", create_upload(description: nil).description
  end

  test "takes a WAV or an MP3 file of up to 500 MB" do
    assert_empty errors_with(byte_size: 500.megabytes, content_type: "audio/x-wav")
    assert_empty errors_with(content_type: "audio/mpeg")

    assert_equal [ "Byte size must be a number of bytes up to 500 MB" ], errors_with(byte_size: 500.megabytes + 1)
    assert_equal [ "Byte size must be a number of bytes up to 500 MB" ], errors_with(byte_size: 0)
    assert_equal [ "Content type must be audio/wav or audio/mpeg" ], errors_with(content_type: "text/plain")
    assert_equal [ "Content type must be audio/wav or audio/mpeg" ], errors_with(content_type: "audio/ogg")
  end

  test "stages its audio under the name of what it is" do
    assert_equal ".wav", create_upload.staged_path.extname
    assert_equal ".mp3", create_upload(uid: OTHER_UID, content_type: "audio/mpeg").staged_path.extname
  end

  test "takes a JPEG under 2 MB as its cover" do
    text = build_upload
    text.cover.attach(io: StringIO.new("not a picture"), filename: "cover.jpg", content_type: "text/plain")
    assert_equal [ "Cover must be a JPEG" ], text.tap(&:valid?).errors.full_messages

    large = build_upload
    large.cover.attach(io: StringIO.new("j" * 2.megabytes), filename: "cover.jpg", content_type: "image/jpeg")
    assert_equal [ "Cover must be smaller than 2 MB" ], large.tap(&:valid?).errors.full_messages
  end

  test "slices in order make the staged file, and the last one queues it for sending once" do
    upload = create_upload

    assert_no_enqueued_jobs do
      assert upload.receive(StringIO.new(AUDIO[0, 25_000]), offset: 0, length: 25_000)
    end
    assert_equal [ "receiving", 25_000 ], [ upload.reload.status, upload.bytes_received ]

    assert_enqueued_jobs 1, only: SoundcloudUploadJob do
      assert upload.receive(StringIO.new(AUDIO[25_000..]), offset: 25_000, length: 15_000)
    end
    assert_equal [ "queued", 40_000 ], [ upload.reload.status, upload.bytes_received ]
    assert_equal AUDIO, File.binread(upload.staged_path)
  end

  test "a slice that is not the next one is not taken" do
    upload = create_upload
    upload.receive(StringIO.new(AUDIO[0, 25_000]), offset: 0, length: 25_000)

    assert_not upload.receive(StringIO.new(AUDIO[30_000..]), offset: 30_000, length: 10_000)
    assert_not upload.receive(StringIO.new(AUDIO[20_000, 10_000]), offset: 20_000, length: 10_000)
    assert_not upload.receive(StringIO.new(AUDIO[25_000..] + "more"), offset: 25_000, length: 15_004)

    assert_equal [ "receiving", 25_000 ], [ upload.reload.status, upload.bytes_received ]
    assert_equal AUDIO[0, 25_000], File.binread(upload.staged_path)
  end

  test "a slice counted by another request meanwhile is not counted twice" do
    upload = create_upload
    behind = SoundcloudUpload.find(upload.id)
    upload.receive(StringIO.new(AUDIO[0, 25_000]), offset: 0, length: 25_000)

    assert_not behind.receive(StringIO.new(AUDIO[0, 25_000]), offset: 0, length: 25_000)
    assert_equal 25_000, behind.bytes_received
    assert_equal AUDIO[0, 25_000], File.binread(upload.staged_path)
  end

  test "an upload that is no longer the account's latest takes no audio" do
    earlier = create_upload
    create_upload(uid: OTHER_UID)

    assert_not_predicate earlier, :awaiting_audio?
    assert_not earlier.receive(StringIO.new(AUDIO), offset: 0, length: AUDIO.bytesize)
    assert_not File.exist?(earlier.staged_path)
  end

  test "receiving with no slice for two minutes reads failed, and is over" do
    upload = create_upload
    upload.receive(StringIO.new(AUDIO[0, 25_000]), offset: 0, length: 25_000)

    travel 119.seconds
    assert_equal [ "receiving", nil ], [ upload.status, upload.error ]
    assert SoundcloudUpload.active_for?(@user)

    travel 2.seconds
    assert_equal [ "failed", STOPPED ], [ upload.status, upload.error ]
    assert_not_predicate upload, :active?
    assert_not_predicate upload, :can_retry?
    assert_not SoundcloudUpload.active_for?(@user)
  end

  test "queued or sending and untouched for half an hour reads interrupted" do
    queued = stage_upload
    travel 29.minutes
    assert_equal [ "queued", nil ], [ queued.status, queued.error ]
    assert queued.claim

    travel 29.minutes
    assert_equal "sending", queued.status
    assert SoundcloudUpload.active_for?(@user)

    travel 2.minutes
    assert_equal [ "interrupted", CUT_OFF ], [ queued.status, queued.error ]
    assert_not SoundcloudUpload.active_for?(@user)
    assert_predicate queued, :can_retry?
  end

  test "a sign of life as the bytes go out keeps a long send from reading as cut off" do
    upload = stage_upload.tap(&:claim)

    travel 20.seconds
    assert_no_changes -> { upload.reload.updated_at } do
      upload.keep_alive
    end

    travel 20.minutes
    upload.keep_alive
    travel 20.minutes

    assert_equal "sending", upload.reload.status
  end

  test "is claimed for sending once" do
    upload = stage_upload
    second = SoundcloudUpload.find(upload.id)

    assert upload.claim
    assert_equal "sending", upload.status
    assert_not second.claim
    assert_not create_upload(uid: OTHER_UID).claim
  end

  test "can be sent again when it stopped, its audio is whole and it is under a day old" do
    upload = stage_upload
    assert_not_predicate upload, :can_retry?

    upload.fail_with "The title is too long."
    assert_equal [ "failed", "The title is too long." ], [ upload.status, upload.error ]
    assert_predicate upload, :can_retry?

    upload.interrupt
    assert_equal [ "interrupted", CUT_OFF ], [ upload.status, upload.error ]
    assert_predicate upload, :can_retry?

    travel 23.hours
    assert_predicate upload, :can_retry?
    travel 2.hours
    assert_not_predicate upload, :can_retry?
  end

  test "cannot be sent again once SoundCloud is known to have made the track" do
    upload = stage_upload.tap { |staged| staged.fail_with "No." }
    assert_predicate upload, :can_retry?

    upload.made Soundcloud::Client::Track.new(urn: "soundcloud:tracks:1", permalink_url: "https://soundcloud.com/fake-artist/track-1")

    assert_not_predicate upload, :can_retry?
    assert_not upload.summary[:can_retry]
  end

  test "ending without a word after the track was made ends done, with the cover left off" do
    track = Soundcloud::Client::Track.new(urn: "soundcloud:tracks:1", permalink_url: "https://soundcloud.com/fake-artist/track-1")
    with_cover = stage_upload(cover: true).tap { |staged| staged.claim }
    with_cover.made track
    with_cover.interrupt
    assert_equal [ "done", "skipped", nil ], [ with_cover.status, with_cover.cover_status, with_cover.error ]
    assert_not File.exist?(with_cover.staged_path)

    without = stage_upload(uid: OTHER_UID).tap { |staged| staged.claim }
    without.made track
    without.interrupt
    assert_equal [ "done", "none" ], [ without.status, without.cover_status ]
  end

  test "one still taking audio makes way for another, and one that has all of it does not" do
    receiving = create_upload
    assert_equal 1, SoundcloudUpload.make_way_for_another(@user)
    assert_equal [ "failed", "Another upload took its place." ], [ receiving.reload.status, receiving.error ]
    assert_not SoundcloudUpload.active_for?(@user)

    queued = stage_upload(uid: OTHER_UID)
    assert_equal 0, SoundcloudUpload.make_way_for_another(@user)
    assert_equal "queued", queued.reload.status
    assert SoundcloudUpload.active_for?(@user)
  end

  test "cannot be sent again once its audio is gone" do
    upload = stage_upload.tap { |staged| staged.fail_with "No." }

    upload.remove_staged_audio

    assert_not_predicate upload, :can_retry?
  end

  test "sending again takes the text as it is now and queues it once more" do
    upload = stage_upload.tap { |staged| staged.fail_with "The title is too long." }

    assert_enqueued_jobs 1, only: SoundcloudUploadJob do
      assert upload.send_again(title: "Drift", description: "", tags: [ "drone" ], sharing: "public", username: "another-artist")
    end

    upload.reload
    assert_equal [ "queued", nil ], [ upload.status, upload.error ]
    assert_equal [ "Drift", "", [ "drone" ], "public", "another-artist" ],
      [ upload.title, upload.description, upload.tags, upload.sharing, upload.username ]
  end

  test "sending again an upload no job ever took puts it back among the running" do
    upload = stage_upload
    travel 31.minutes
    assert_equal "interrupted", upload.status

    assert upload.send_again(title: upload.title)

    assert_equal [ "queued", nil ], [ upload.reload.status, upload.error ]
    assert_predicate upload, :active?
  end

  test "sending again with text over a limit changes nothing" do
    upload = stage_upload.tap { |staged| staged.fail_with "No." }

    assert_no_enqueued_jobs do
      assert_not upload.send_again(title: "t" * 101)
    end

    assert_equal [ "Title is too long (maximum is 100 characters)" ], upload.errors.full_messages
    assert_equal [ "failed", "Drift in D dorian" ], [ upload.reload.status, upload.title ]
  end

  test "a new upload removes the audio staged for every earlier one of the account" do
    earlier = stage_upload.tap { |staged| staged.fail_with "No." }
    theirs = stage_upload(user: users(:other))

    create_upload(uid: OTHER_UID)

    assert_not File.exist?(earlier.staged_path)
    assert_not_predicate earlier, :can_retry?
    assert File.exist?(theirs.staged_path)
  end

  test "goes with its account, staged audio and all" do
    upload = stage_upload

    @user.destroy!

    assert_not SoundcloudUpload.exists?(upload.id)
    assert_not File.exist?(upload.staged_path)
  end

  test "the latest upload of an account is the one created last" do
    assert_nil SoundcloudUpload.latest_for(@user)

    create_upload.fail_with "No."
    latest = create_upload(uid: OTHER_UID)
    create_upload(user: users(:other))

    assert_equal latest, SoundcloudUpload.latest_for(@user)
  end

  test "its summary is what the page shows of it, as it reads now" do
    upload = stage_upload(cover: true)

    assert_equal({ uid: UID, status: "queued", title: "Drift in D dorian", description: "Two sounds, 2′04″.",
                   tags: [ "ambient", "tape loop" ], sharing: "private", byte_size: 40_000, bytes_received: 40_000,
                   duration: 124.5, permalink_url: nil, cover: "pending", error: nil, can_retry: false,
                   username: "fake-artist" }, upload.summary)

    travel 31.minutes
    assert_equal({ status: "interrupted", error: CUT_OFF, can_retry: true }, upload.summary.slice(:status, :error, :can_retry))
  end

  private
    def build_upload(user: @user, **attributes)
      SoundcloudUpload.new(user: user, uid: OTHER_UID, title: "Drift", byte_size: AUDIO.bytesize, content_type: "audio/wav", **attributes)
    end

    def errors_with(**attributes)
      build_upload(**attributes).tap(&:valid?).errors.full_messages
    end
end
