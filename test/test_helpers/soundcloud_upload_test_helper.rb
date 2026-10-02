# What the upload tests share: staged audio kept out of the repo's storage, an account that is
# connected to the stand-in, and an upload whose audio the server already has.
module SoundcloudUploadTestHelper
  extend ActiveSupport::Concern

  # Bytes that are no valid text in any encoding, more than one read's worth of them.
  AUDIO = Random.new(11).bytes(40_000).freeze
  JPEG = Random.new(12).bytes(3_000).freeze

  UID = "2f1c9d0a-7b6e-4c35-9a41-5d8e3b7c6f10".freeze
  OTHER_UID = "9b8a7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d".freeze

  included do
    # Each test stages its audio in a directory of its own: the workers run side by side.
    setup do
      @held_staging_root = SoundcloudUpload.staging_root
      SoundcloudUpload.staging_root = Pathname(Dir.mktmpdir("soundcloud", Rails.root.join("tmp")))
    end

    teardown do
      FileUtils.rm_rf SoundcloudUpload.staging_root
      SoundcloudUpload.staging_root = @held_staging_root
    end
  end

  # As if the owner had connected: a sign-in the stand-in accepts.
  def connect_to(fake, user: @user, expires_at: 1.hour.from_now)
    user.create_soundcloud_connection!(**fake.issue_tokens.slice(:access_token, :refresh_token), expires_at: expires_at,
      redirect_uri: "https://ambient.town/soundcloud/callback", urn: "soundcloud:users:1", username: "fake-artist",
      permalink_url: "https://soundcloud.com/fake-artist")
  end

  # An upload the page has created and sent no audio for yet.
  def create_upload(user: @user, uid: UID, cover: false, **attributes)
    SoundcloudUpload.new(user: user, uid: uid, title: "Drift in D dorian", description: "Two sounds, 2′04″.",
      tags: [ "ambient", "tape loop" ], byte_size: AUDIO.bytesize, content_type: "audio/wav", duration: 124.5,
      username: "fake-artist", **attributes).tap do |upload|
        upload.cover.attach(io: StringIO.new(JPEG), filename: "cover.jpg", content_type: "image/jpeg") if cover
        upload.save!
      end
  end

  # An upload whose audio is all in, waiting for the job.
  def stage_upload(**attributes)
    create_upload(**attributes).tap { |upload| upload.receive(StringIO.new(AUDIO), offset: 0, length: AUDIO.bytesize) }
  end
end
