require "test_helper"

class Pieces::SoundFilesControllerTest < ActionDispatch::IntegrationTest
  SCORE = { "id" => "ambient-live", "tracks" => [], "groups" => [ { "id" => "clips" } ] }.freeze
  # What the page names each fixture by: the first half of the SHA-256 of its bytes, in hex.
  TONE_UID = "2f6885059b932b9bd1bd4e9ada0e6997".freeze
  TEXT_UID = "13b518c83e2b1d3720e6be2bd7c258c5".freeze
  # The hashes of no bytes here, and what a page that is handed no hash names a file by.
  UID = "9f86d081884c7d659a2feaa0c55ad015".freeze
  OTHER_UID = "2c26b46b68ffc68ff99b453c1d304134".freeze
  CHECKSUM_UID = "crc-0a1b2c3d-25ac".freeze
  NOT_WITH_THE_PIECE = "That sound's file is not with this piece."
  NOT_ITS_BYTES = "An audio file sent to a piece that is shared with you goes by the hash of its own bytes."
  ENDED = { "error" => "This piece is no longer shared with you.", "share" => "ended" }.freeze

  setup do
    @owner = users(:owner)
    @friend = users(:other)
    @piece = @owner.arrangements.create!(name: "Dusk", score: SCORE)
    @share = PieceShare.share(@piece, @friend.email_address)
    @share.open_by(@friend)
    sign_in_as @friend
  end

  test "a file that a person the piece is shared with uploads through it under the hash of its bytes is kept in the owner's account, where the owner fetches it as any of their own" do
    assert_difference -> { @owner.sound_files.count }, +1 do
      post arrangement_sound_files_path(@piece), params: { uid: TONE_UID, audio: audio }
    end
    assert_response :ok
    assert_equal({ "uid" => TONE_UID }, response.parsed_body)
    assert_equal 0, @friend.sound_files.count

    sign_in_as @owner
    get sound_file_path(TONE_UID)
    assert_response :success
    assert_equal file_fixture("tone.wav").binread, response.body
  end

  test "a save by that person which names the file they just uploaded goes in" do
    post arrangement_sound_files_path(@piece), params: { uid: TONE_UID, audio: audio }

    patch arrangement_path(@piece), params: { score: SCORE, made: [], files: [ named(TONE_UID) ], revision: 0 }, as: :json

    assert_response :success
    assert_equal [ TONE_UID ], @piece.reload.file_uids
  end

  test "a file from that person under a uid that is not the hash of its bytes is refused, and so is one under a checksum" do
    # The owner has a file under this very uid: the answer does not say so.
    keep TEXT_UID, "not_audio.txt"

    [ UID, TEXT_UID, CHECKSUM_UID, "../etc", "" ].each do |uid|
      assert_no_difference [ -> { SoundFile.count }, -> { ActiveStorage::Blob.count } ] do
        post arrangement_sound_files_path(@piece), params: { uid: uid, audio: audio }
      end
      assert_response :unprocessable_entity, "expected #{uid.inspect} to be refused"
      assert_equal({ "error" => NOT_ITS_BYTES }, response.parsed_body)
    end

    # With no file there are no bytes for the uid to be the hash of.
    post arrangement_sound_files_path(@piece), params: { uid: TEXT_UID }
    assert_response :unprocessable_entity
    assert_equal({ "error" => NOT_ITS_BYTES }, response.parsed_body)
  end

  test "the owner's own uploads go by a checksum too, through the piece and on the path they always had" do
    sign_in_as @owner

    post arrangement_sound_files_path(@piece), params: { uid: CHECKSUM_UID, audio: audio }
    assert_response :ok

    post arrangement_sound_files_path(@piece), params: { uid: UID, audio: audio }
    assert_response :ok

    post sound_files_path, params: { uid: "crc-0a1b2c3d-4f00", audio: audio }
    assert_response :created
    assert_equal [ CHECKSUM_UID, UID, "crc-0a1b2c3d-4f00" ].sort, @owner.sound_files.pluck(:uid).sort
  end

  test "an upload is answered the same whether or not the owner had the file, and one they had stays as it was" do
    held = keep(TONE_UID)

    assert_no_difference [ -> { SoundFile.count }, -> { ActiveStorage::Blob.count } ] do
      post arrangement_sound_files_path(@piece), params: { uid: TONE_UID, audio: audio }
    end
    assert_response :ok
    assert_equal({ "uid" => TONE_UID }, response.parsed_body)
    assert_equal held.audio.blob, @owner.sound_files.find_by!(uid: TONE_UID).audio.blob

    post arrangement_sound_files_path(@piece), params: { uid: TEXT_UID, audio: fixture_file_upload("not_audio.txt", "text/plain") }
    assert_response :ok
    assert_equal({ "uid" => TEXT_UID }, response.parsed_body)
    assert_equal file_fixture("not_audio.txt").binread, @owner.sound_files.find_by!(uid: TEXT_UID).audio.download
  end

  test "the list is of the files the piece names that its owner has, and of no other file of theirs" do
    [ UID, OTHER_UID, TONE_UID, TEXT_UID ].each { |uid| keep uid }
    @piece.update!(files: [ named(UID), named(TONE_UID) ])
    @owner.arrangements.create!(name: "Dawn", score: SCORE, files: [ named(OTHER_UID) ])
    # Named by the piece, and no longer in the account.
    @owner.sound_files.find_by!(uid: TONE_UID).destroy!

    get arrangement_sound_files_path(@piece)

    assert_response :success
    assert_equal({ "sound_files" => [ UID ] }, response.parsed_body)
  end

  test "a file the piece names is handed back as it came, as something to save, and one that only another piece of the owner names is not" do
    keep UID, "not_audio.txt"
    keep OTHER_UID
    @piece.update!(files: [ named(UID) ])
    @owner.arrangements.create!(name: "Dawn", score: SCORE, files: [ named(OTHER_UID) ])

    get arrangement_sound_file_path(@piece, OTHER_UID)
    assert_response :not_found
    assert_equal({ "error" => NOT_WITH_THE_PIECE }, response.parsed_body)

    get arrangement_sound_file_path(@piece, UID)
    assert_response :success
    assert_equal "application/octet-stream", response.media_type
    assert_match(/\Aattachment/, response.headers["Content-Disposition"])
    assert_equal file_fixture("not_audio.txt").binread, response.body
  end

  test "a file that was uploaded through the piece and that no save has named yet is not fetched through it" do
    post arrangement_sound_files_path(@piece), params: { uid: TONE_UID, audio: audio }

    get arrangement_sound_file_path(@piece, TONE_UID)

    assert_response :not_found
    assert_equal({ "error" => NOT_WITH_THE_PIECE }, response.parsed_body)
  end

  test "behind the server that stands in front in production, that server is handed the file to send" do
    keep UID
    @piece.update!(files: [ named(UID) ])

    get arrangement_sound_file_path(@piece, UID), headers: { "X-Sendfile-Type" => "X-Sendfile" }

    assert_response :success
    assert_equal ActiveStorage::Blob.service.path_for(@owner.sound_files.find_by!(uid: UID).audio.key), response.headers["X-Sendfile"]
    assert_equal "identity", response.headers["Content-Encoding"]
    assert_empty response.body
  end

  test "a file the piece names that is gone from the disk is answered as one that is not with the piece, not with an error page" do
    keep UID
    @piece.update!(files: [ named(UID) ])
    File.delete ActiveStorage::Blob.service.path_for(@owner.sound_files.find_by!(uid: UID).audio.key)

    get arrangement_sound_file_path(@piece, UID)
    assert_response :not_found
    assert_equal({ "error" => NOT_WITH_THE_PIECE }, response.parsed_body)

    get arrangement_sound_file_path(@piece, UID), headers: { "X-Sendfile-Type" => "X-Sendfile" }
    assert_response :not_found
    assert_nil response.headers["X-Sendfile"]
  end

  test "what has no file, and a uid that is not one, are refused to the owner through the piece as on their own path" do
    sign_in_as @owner

    assert_no_difference -> { SoundFile.count } do
      post arrangement_sound_files_path(@piece), params: { uid: UID }
      assert_response :unprocessable_entity
      assert_equal "Audio must be attached", response.parsed_body["error"]

      post arrangement_sound_files_path(@piece), params: { uid: UID, audio: "not a file" }
      assert_response :unprocessable_entity

      post arrangement_sound_files_path(@piece), params: { uid: "../etc", audio: audio }
      assert_response :unprocessable_entity
      assert_equal "Uid is not a sound file's id", response.parsed_body["error"]

      post arrangement_sound_files_path(@piece), params: { audio: audio }
      assert_response :unprocessable_entity
    end
  end

  test "a file whose bytes the disk would not take is not in the owner's account, and is taken when sent again" do
    while_the_disk_takes_nothing do
      assert_no_difference -> { SoundFile.count } do
        post arrangement_sound_files_path(@piece), params: { uid: TONE_UID, audio: audio }
      end
      assert_response :insufficient_storage
      assert_equal AccountEndpoint::NOT_STORED, response.parsed_body["error"]
    end

    post arrangement_sound_files_path(@piece), params: { uid: TONE_UID, audio: audio }
    assert_response :ok
    assert_equal file_fixture("tone.wav").binread, @owner.sound_files.find_by!(uid: TONE_UID).audio.download
  end

  test "a file from that person that could not be read to tell its hash is answered as one the disk would not take" do
    while_no_upload_can_be_read do
      assert_no_difference -> { SoundFile.count } do
        post arrangement_sound_files_path(@piece), params: { uid: TONE_UID, audio: audio }
      end
      assert_response :insufficient_storage
      assert_equal AccountEndpoint::NOT_STORED, response.parsed_body["error"]
    end
  end

  test "the same file sent twice at once is in the owner's account once, and neither upload is refused" do
    while_the_same_file_lands_from_elsewhere do
      post arrangement_sound_files_path(@piece), params: { uid: TONE_UID, audio: audio }
    end

    assert_response :ok
    assert_equal({ "uid" => TONE_UID }, response.parsed_body)
    assert_equal 1, @owner.sound_files.where(uid: TONE_UID).count
  end

  test "once the share has ended, each of the three is refused as an ended share" do
    keep UID
    @piece.update!(files: [ named(UID) ])
    @share.end!

    get arrangement_sound_files_path(@piece)
    assert_response :forbidden
    assert_equal ENDED, response.parsed_body

    get arrangement_sound_file_path(@piece, UID)
    assert_response :forbidden
    assert_equal ENDED, response.parsed_body

    assert_no_difference -> { SoundFile.count } do
      post arrangement_sound_files_path(@piece), params: { uid: TONE_UID, audio: audio }
    end
    assert_response :forbidden
    assert_equal ENDED, response.parsed_body
  end

  test "someone the piece was never shared with is told there is no such piece, and nobody signed in is told to sign in" do
    keep UID
    @piece.update!(files: [ named(UID) ])
    stranger = User.create!(email_address: "third@example.com", name: "Kit", password: "a long password")
    gone = { "error" => "That saved session is gone.", "account" => stranger.public_id }

    sign_in_as stranger
    get arrangement_sound_files_path(@piece)
    assert_response :not_found
    assert_equal gone, response.parsed_body

    get arrangement_sound_file_path(@piece, UID)
    assert_response :not_found
    assert_equal gone, response.parsed_body

    assert_no_difference -> { SoundFile.count } do
      post arrangement_sound_files_path(@piece), params: { uid: TONE_UID, audio: audio }
    end
    assert_response :not_found
    assert_equal gone, response.parsed_body

    sign_out
    get arrangement_sound_file_path(@piece, UID)
    assert_response :unauthorized
    assert_equal "Sign in to save sessions and open them again.", response.parsed_body["error"]
  end

  private
    def audio
      fixture_file_upload("tone.wav", "audio/wav")
    end

    # A file in the owner's account, as their own page uploaded it.
    def keep(uid, fixture = "tone.wav")
      @owner.sound_files.new(uid: uid).tap { |file| file.audio.attach(io: file_fixture(fixture).open, filename: uid) }.tap(&:save!)
    end

    # A file as the page lists it with a saved session; the server reads the uid.
    def named(uid)
      { "sampleId" => -1, "uid" => uid, "name" => "Rain.mp3", "file" => "audio/files/#{uid}.mp3", "type" => "audio/mpeg" }
    end

    # As with the disk full: the row is written, and the bytes that follow it are not.
    def while_the_disk_takes_nothing
      disk = ActiveStorage::Blob.service
      disk.define_singleton_method(:upload) { |*, **| raise Errno::ENOSPC }
      yield
    ensure
      disk.singleton_class.send(:remove_method, :upload)
    end

    # As when the disk gives an upload up before it was read through: its hash cannot be told.
    def while_no_upload_can_be_read
      read = SoundFile.method(:uid_of)
      SoundFile.define_singleton_method(:uid_of) { |_path| raise Errno::EIO }
      yield
    ensure
      SoundFile.define_singleton_method(:uid_of, read)
    end

    # Another upload of the same file goes in right after the request's first look for it.
    def while_the_same_file_lands_from_elsewhere
      landed = false
      looks = ActiveSupport::Notifications.subscribe("sql.active_record") do |event|
        next if landed || !event.payload[:sql].include?('FROM "sound_files"')

        landed = true
        keep TONE_UID
      end
      yield
    ensure
      ActiveSupport::Notifications.unsubscribe(looks)
    end
end
