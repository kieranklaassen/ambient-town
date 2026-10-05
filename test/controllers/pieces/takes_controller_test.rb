require "test_helper"

class Pieces::TakesControllerTest < ActionDispatch::IntegrationTest
  SCORE = { "id" => "ambient-live", "tracks" => [], "groups" => [ { "id" => "clips" } ] }.freeze
  UID = "0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11".freeze
  OTHER_UID = "7c1d2a90-33aa-4b1e-8d6f-5a4e1b2c3d4e".freeze
  THIRD_UID = "3e2f1a0b-9c8d-4e7f-a6b5-c4d3e2f1a0b9".freeze
  FILE_UID = "9f86d081884c7d659a2feaa0c55ad015".freeze
  OTHER_FILE_UID = "2c26b46b68ffc68ff99b453c1d304134".freeze
  NOT_WITH_THE_PIECE = "The audio of that take is not with this piece."
  NO_ID_OF_ITS_OWN = "A take sent to a piece that is shared with you goes by an id of its own."
  ENDED = { "error" => "This piece is no longer shared with you.", "share" => "ended" }.freeze

  setup do
    @owner = users(:owner)
    @friend = users(:other)
    @piece = @owner.arrangements.create!(name: "Dusk", score: SCORE)
    @share = PieceShare.share(@piece, @friend.email_address)
    @share.open_by(@friend)
    sign_in_as @friend
  end

  test "a take that a person the piece is shared with uploads through it is kept in the owner's account, where the owner fetches it as any of their own" do
    assert_difference -> { @owner.takes.count }, +1 do
      post arrangement_takes_path(@piece), params: { uid: UID, audio: wav }
    end
    assert_response :ok
    assert_equal({ "uid" => UID }, response.parsed_body)
    assert_equal 0, @friend.takes.count

    sign_in_as @owner
    get take_path(UID)
    assert_response :success
    assert_equal file_fixture("tone.wav").binread, response.body
  end

  test "a save by that person which names the take they just uploaded goes in" do
    post arrangement_takes_path(@piece), params: { uid: UID, audio: wav }

    patch arrangement_path(@piece), params: { score: SCORE, made: [], takes: [ named(UID) ], revision: 0 }, as: :json

    assert_response :success
    assert_equal [ UID ], @piece.reload.take_uids
  end

  test "the list is of the takes the piece names that its owner has, and of no other take of theirs" do
    [ UID, OTHER_UID, THIRD_UID, FILE_UID ].each { |uid| keep uid }
    @piece.update!(takes: [ named(UID), named(THIRD_UID) ])
    @owner.arrangements.create!(name: "Dawn", score: SCORE, takes: [ named(OTHER_UID) ])
    # Named by the piece, and no longer in the account.
    @owner.takes.find_by!(uid: THIRD_UID).destroy!

    get arrangement_takes_path(@piece)

    assert_response :success
    assert_equal({ "takes" => [ UID ] }, response.parsed_body)
  end

  test "a take the piece names is handed back as it was uploaded, and one that only another piece of the owner names is not" do
    [ UID, OTHER_UID ].each { |uid| keep uid }
    @piece.update!(takes: [ named(UID) ])
    @owner.arrangements.create!(name: "Dawn", score: SCORE, takes: [ named(OTHER_UID) ])

    get arrangement_take_path(@piece, OTHER_UID)
    assert_response :not_found
    assert_equal({ "error" => NOT_WITH_THE_PIECE }, response.parsed_body)

    get arrangement_take_path(@piece, UID)
    assert_response :success
    assert_equal "audio/wav", response.media_type
    assert_match(/\Aattachment/, response.headers["Content-Disposition"])
    assert_equal file_fixture("tone.wav").binread, response.body
  end

  test "a take that was uploaded through the piece and that no save has named yet is not fetched through it" do
    post arrangement_takes_path(@piece), params: { uid: UID, audio: wav }

    get arrangement_take_path(@piece, UID)

    assert_response :not_found
    assert_equal({ "error" => NOT_WITH_THE_PIECE }, response.parsed_body)
  end

  test "behind the server that stands in front in production, that server is handed the audio to send" do
    keep UID
    @piece.update!(takes: [ named(UID) ])

    get arrangement_take_path(@piece, UID), headers: { "X-Sendfile-Type" => "X-Sendfile" }

    assert_response :success
    assert_equal ActiveStorage::Blob.service.path_for(@owner.takes.find_by!(uid: UID).audio.key), response.headers["X-Sendfile"]
    assert_equal "identity", response.headers["Content-Encoding"]
    assert_empty response.body
  end

  test "a take the piece names whose file is gone from the disk is answered as one that is not with the piece, not with an error page" do
    keep UID
    @piece.update!(takes: [ named(UID) ])
    File.delete ActiveStorage::Blob.service.path_for(@owner.takes.find_by!(uid: UID).audio.key)

    get arrangement_take_path(@piece, UID)
    assert_response :not_found
    assert_equal({ "error" => NOT_WITH_THE_PIECE }, response.parsed_body)

    get arrangement_take_path(@piece, UID), headers: { "X-Sendfile-Type" => "X-Sendfile" }
    assert_response :not_found
    assert_nil response.headers["X-Sendfile"]
  end

  test "an upload is answered the same whether or not the owner had the take, and one they had stays as it was" do
    held = keep(UID)

    assert_no_difference [ -> { Take.count }, -> { ActiveStorage::Blob.count } ] do
      post arrangement_takes_path(@piece), params: { uid: UID, audio: other_wav }
    end
    assert_response :ok
    assert_equal({ "uid" => UID }, response.parsed_body)
    assert_equal file_fixture("tone.wav").binread, held.reload.audio.download

    post arrangement_takes_path(@piece), params: { uid: OTHER_UID, audio: other_wav }
    assert_response :ok
    assert_equal({ "uid" => OTHER_UID }, response.parsed_body)
    assert_equal other_bytes, @owner.takes.find_by!(uid: OTHER_UID).audio.download
  end

  # What a take's audio was made from cannot be checked, and the page takes whatever an
  # account has under an audio file's id for that file's audio, in every piece that carries
  # the file. Anyone who has the file can tell that id. So a person the piece is shared with
  # sends a take under a UUID and under nothing else, and is told the same whatever the
  # owner has.
  test "a take from a person the piece is shared with is refused under the id of an audio file, whether or not the owner has one there, and kept under a UUID" do
    held = keep(FILE_UID)

    # The last is no take's id of any form, and is told the same.
    [ FILE_UID, "#{FILE_UID}-2", OTHER_FILE_UID, "crc-0a1b2c3d-4f00", "../etc" ].each do |uid|
      assert_no_difference [ -> { Take.count }, -> { ActiveStorage::Blob.count } ] do
        # Refused before anything of the owner's is looked for.
        assert_no_queries_match(/"takes"/) do
          post arrangement_takes_path(@piece), params: { uid: uid, audio: other_wav }
        end
      end
      assert_response :unprocessable_entity, "expected #{uid} to be refused"
      assert_equal({ "error" => NO_ID_OF_ITS_OWN }, response.parsed_body)
    end
    assert_equal file_fixture("tone.wav").binread, held.reload.audio.download

    # Under a UUID it is kept, as it always was.
    post arrangement_takes_path(@piece), params: { uid: UID, audio: other_wav }
    assert_response :ok
    assert_equal [ FILE_UID, UID ].sort, @owner.takes.pluck(:uid).sort
    assert_equal other_bytes, @owner.takes.find_by!(uid: UID).audio.download
  end

  test "the owner's own uploads go by every form of id, through the piece and on the path they always had" do
    sign_in_as @owner

    [ OTHER_FILE_UID, "#{FILE_UID}-2", "crc-0a1b2c3d-4f01", OTHER_UID ].each do |uid|
      post arrangement_takes_path(@piece), params: { uid: uid, audio: wav }
      assert_response :ok, "expected #{uid} to be kept"
    end

    [ "#{OTHER_FILE_UID}-2", "crc-0a1b2c3d-4f00", UID ].each do |uid|
      post takes_path, params: { uid: uid, audio: wav }
      assert_response :created, "expected #{uid} to be kept"
    end
    assert_equal [ OTHER_FILE_UID, "#{FILE_UID}-2", "crc-0a1b2c3d-4f01", OTHER_UID, "#{OTHER_FILE_UID}-2", "crc-0a1b2c3d-4f00", UID ].sort,
      @owner.takes.pluck(:uid).sort

    # What is no take's id is refused as the model refuses it.
    post arrangement_takes_path(@piece), params: { uid: "../etc", audio: wav }
    assert_response :unprocessable_entity
    assert_equal "Uid is not a take's id", response.parsed_body["error"]
  end

  test "what is not a take is refused through the piece as it is on the owner's own path" do
    assert_no_difference -> { Take.count } do
      post arrangement_takes_path(@piece), params: { uid: UID }
      assert_response :unprocessable_entity
      assert_equal "Audio must be attached", response.parsed_body["error"]

      post arrangement_takes_path(@piece), params: { uid: UID, audio: "not a file" }
      assert_response :unprocessable_entity

      post arrangement_takes_path(@piece), params: { uid: UID, audio: fixture_file_upload("not_audio.txt", "text/plain") }
      assert_response :unprocessable_entity
      assert_equal "Audio must be a WAV file", response.parsed_body["error"]

      post arrangement_takes_path(@piece), params: { audio: wav }
      assert_response :unprocessable_entity
    end
  end

  test "a take of 97 MB is refused through the piece as it is on the owner's own path" do
    Tempfile.create([ "long", ".wav" ]) do |file|
      file.binmode
      file.write file_fixture("tone.wav").binread
      file.truncate 97.megabytes
      file.close

      assert_no_difference [ -> { Take.count }, -> { ActiveStorage::Blob.count } ] do
        post arrangement_takes_path(@piece), params: { uid: UID, audio: Rack::Test::UploadedFile.new(file.path, "audio/wav") }
      end
      assert_response :unprocessable_entity
      assert_equal({ "error" => "Audio must be smaller than 96MB" }, response.parsed_body)

      sign_in_as @owner
      post takes_path, params: { uid: UID, audio: Rack::Test::UploadedFile.new(file.path, "audio/wav") }
      assert_response :unprocessable_entity
      assert_equal({ "error" => "Audio must be smaller than 96MB" }, response.parsed_body)
    end
  end

  test "a take whose audio the disk would not take is not in the owner's account, and is taken when sent again" do
    while_the_disk_takes_nothing do
      assert_no_difference -> { Take.count } do
        post arrangement_takes_path(@piece), params: { uid: UID, audio: wav }
      end
      assert_response :insufficient_storage
      assert_equal AccountEndpoint::NOT_STORED, response.parsed_body["error"]
    end

    post arrangement_takes_path(@piece), params: { uid: UID, audio: wav }
    assert_response :ok
    assert_equal file_fixture("tone.wav").binread, @owner.takes.find_by!(uid: UID).audio.download
  end

  test "the same take sent twice at once is in the owner's account once, and neither upload is refused" do
    while_the_same_take_lands_from_elsewhere do
      post arrangement_takes_path(@piece), params: { uid: UID, audio: wav }
    end

    assert_response :ok
    assert_equal({ "uid" => UID }, response.parsed_body)
    assert_equal 1, @owner.takes.where(uid: UID).count
  end

  test "once the share has ended, each of the three is refused as an ended share" do
    keep UID
    @piece.update!(takes: [ named(UID) ])
    @share.end!

    get arrangement_takes_path(@piece)
    assert_response :forbidden
    assert_equal ENDED, response.parsed_body

    get arrangement_take_path(@piece, UID)
    assert_response :forbidden
    assert_equal ENDED, response.parsed_body

    assert_no_difference -> { Take.count } do
      post arrangement_takes_path(@piece), params: { uid: OTHER_UID, audio: wav }
    end
    assert_response :forbidden
    assert_equal ENDED, response.parsed_body
  end

  test "someone the piece was never shared with is told there is no such piece, and nobody signed in is told to sign in" do
    keep UID
    @piece.update!(takes: [ named(UID) ])
    stranger = User.create!(email_address: "third@example.com", name: "Kit", password: "a long password")
    gone = { "error" => "That saved session is gone.", "account" => stranger.public_id }

    sign_in_as stranger
    get arrangement_takes_path(@piece)
    assert_response :not_found
    assert_equal gone, response.parsed_body

    get arrangement_take_path(@piece, UID)
    assert_response :not_found
    assert_equal gone, response.parsed_body

    assert_no_difference -> { Take.count } do
      post arrangement_takes_path(@piece), params: { uid: OTHER_UID, audio: wav }
    end
    assert_response :not_found
    assert_equal gone, response.parsed_body

    sign_out
    get arrangement_take_path(@piece, UID)
    assert_response :unauthorized
    assert_equal "Sign in to save sessions and open them again.", response.parsed_body["error"]
  end

  private
    def wav
      fixture_file_upload("tone.wav", "audio/wav")
    end

    # A WAV of other audio: the fixture with its last sample changed.
    def other_bytes
      file_fixture("tone.wav").binread.tap { |bytes| bytes.setbyte(-1, bytes.getbyte(-1) ^ 1) }
    end

    def other_wav
      Rack::Test::UploadedFile.new(StringIO.new(other_bytes), "audio/wav", original_filename: "other.wav")
    end

    # A take in the owner's account, as their own page uploaded it.
    def keep(uid)
      @owner.takes.new(uid: uid).tap do |take|
        take.audio.attach(io: file_fixture("tone.wav").open, filename: "#{uid}.wav", content_type: "audio/wav")
      end.tap(&:save!)
    end

    # A take as the page lists it with a saved session; the server reads the uid.
    def named(uid)
      { "sampleId" => 3_000_000_001, "uid" => uid, "name" => "Take 1", "durationSec" => 1.0 }
    end

    # As with the disk full: the row is written, and the bytes that follow it are not.
    def while_the_disk_takes_nothing
      disk = ActiveStorage::Blob.service
      disk.define_singleton_method(:upload) { |*, **| raise Errno::ENOSPC }
      yield
    ensure
      disk.singleton_class.send(:remove_method, :upload)
    end

    # Another upload of the same take goes in right after the request's first look for it.
    def while_the_same_take_lands_from_elsewhere
      landed = false
      looks = ActiveSupport::Notifications.subscribe("sql.active_record") do |event|
        next if landed || !event.payload[:sql].include?('FROM "takes"')

        landed = true
        keep UID
      end
      yield
    ensure
      ActiveSupport::Notifications.unsubscribe(looks)
    end
end
