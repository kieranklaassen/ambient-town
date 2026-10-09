require "test_helper"

class ExportsControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  # A slice of a file goes as raw bytes.
  OCTETS = { "CONTENT_TYPE" => "application/octet-stream" }.freeze

  # A WAV by how it begins (RIFF, a length, WAVE), and an MP3 by the first bytes the page's
  # own encoder writes. The rest are no valid text in any encoding.
  WAV = ("RIFF".b + [ 59_992 ].pack("V") + "WAVE".b + Random.new(51).bytes(59_988)).freeze
  MP3 = ("\xFF\xFB\xE0\x64".b + Random.new(52).bytes(29_996)).freeze

  UID = "2f1c9d0a-7b6e-4c35-9a41-5d8e3b7c6f10".freeze
  OTHER_UID = "9b8a7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d".freeze

  LIMITS = { "files" => 100, "bytes" => 5_368_709_120, "file_bytes" => 1_258_291_200 }.freeze

  SIGNED_OUT = "Sign in to keep exports in your account."
  GONE = "This export is no longer on the server: it was deleted, or it went too long without the rest of it."
  NOT_THERE = "That export is not in your account. It may have been deleted already."

  # Each test keeps its arriving files in a directory of its own: the workers run side by side.
  setup do
    @user = users(:owner)
    @held_root, @held_headroom = Export.staging_root, Export.headroom
    Export.staging_root = @root = Pathname(Dir.mktmpdir("exports", Rails.root.join("tmp")))
    sign_in_as(@user)
  end

  teardown do
    FileUtils.rm_rf @root
    Export.staging_root, Export.headroom = @held_root, @held_headroom
  end

  test "signed out, every action says so as JSON in this feature's own words, and nothing is kept or removed" do
    keep
    sign_out

    [ -> { get exports_path },
      -> { post exports_path, params: form(MP3, uid: OTHER_UID, name: "dusk.mp3", content_type: "audio/mpeg") },
      -> { put_slice UID, 0, WAV },
      -> { get audio_export_path(UID) },
      -> { delete export_path(UID) }
    ].each do |ask|
      assert_no_difference -> { Export.count } do
        ask.call
      end
      assert_response :unauthorized
      assert_equal SIGNED_OUT, response.parsed_body["error"]
    end
  end

  test "a file is announced, sent, and from its last byte kept and listed with what the page measured of it" do
    post exports_path, params: form(WAV, lufs: -16.4, peak: -1.0, piece: "Dusk", made_on: "Mac app")

    assert_response :created
    assert_equal "receiving", response.parsed_body["status"]
    assert_equal 0, response.parsed_body["bytes_received"]
    get exports_path
    assert_equal [], response.parsed_body["exports"]

    put_slice UID, 0, WAV

    assert_response :success
    assert_equal "kept", response.parsed_body["status"]

    get exports_path
    assert_response :success
    listed = response.parsed_body["exports"].sole
    assert_equal({ "uid" => UID, "name" => "dusk.wav", "format" => "wav", "status" => "kept", "byte_size" => WAV.bytesize,
                   "bytes_received" => WAV.bytesize, "duration" => 61.5, "lufs" => -16.4, "peak" => -1.0, "piece" => "Dusk",
                   "made_on" => "Mac app", "url" => "/exports/#{UID}/audio" }, listed.except("kept_at"))
    assert_in_delta Time.current, Time.iso8601(listed["kept_at"]), 5
    assert_equal LIMITS, response.parsed_body["limits"]
    assert_equal({ "files" => 1, "bytes" => WAV.bytesize }, response.parsed_body["used"])
  end

  test "the kept file is handed back as it was exported, under its own name, and the arriving file is gone from the disk" do
    export = keep

    assert_not File.exist?(export.staged_path)
    assert_equal "test", export.audio.blob.service_name

    get audio_export_path(UID)

    assert_response :success
    assert_equal "audio/wav", response.media_type
    assert_match(/\Aattachment; filename="dusk\.wav"/, response.headers["Content-Disposition"])
    assert_equal WAV, response.body
    assert_equal ActiveStorage::Blob.service.path_for(export.audio.key), controller.response.stream.to_path
  end

  test "a file arrives in slices, each where the last one ended, and one out of step is told where to carry on" do
    announce

    put_slice UID, 0, WAV.byteslice(0, 20_000)
    assert_response :success
    assert_equal [ "receiving", 20_000 ], response.parsed_body.values_at("status", "bytes_received")

    put_slice UID, 30_000, WAV.byteslice(30_000, 10_000)
    assert_response :conflict
    assert_equal 20_000, response.parsed_body["bytes_received"]

    # One the server already holds is answered as if it had just been written.
    put_slice UID, 0, WAV.byteslice(0, 20_000)
    assert_response :success
    assert_equal 20_000, response.parsed_body["bytes_received"]

    put_slice UID, 20_000, WAV.byteslice(20_000..)
    assert_response :success
    assert_equal "kept", response.parsed_body["status"]

    get audio_export_path(UID)
    assert_equal WAV, response.body
  end

  test "announcing the same file again makes one export, and says how much of it the server holds" do
    announce
    put_slice UID, 0, WAV.byteslice(0, 20_000)

    assert_no_difference -> { Export.count } do
      post exports_path, params: form(WAV)
    end
    assert_response :ok
    assert_equal [ "receiving", 20_000 ], response.parsed_body.values_at("status", "bytes_received")
  end

  test "a slice with no length, or of more than was announced, is refused" do
    announce

    put audio_export_path(UID, offset: 0), headers: OCTETS
    assert_response :unprocessable_entity
    assert_equal "A slice is sent with its length, and is 8 MB at most.", response.parsed_body["error"]

    put_slice UID, 0, WAV + "more"
    assert_response :unprocessable_entity
    assert_equal "That is more than this file was announced with. Export the piece again.", response.parsed_body["error"]
  end

  test "what does not begin as the kind it was announced as is not kept, and its export goes at the first slice" do
    announce

    put_slice UID, 0, MP3.byteslice(0, 10_000)

    assert_response :unprocessable_entity
    assert_equal "What arrived is not the WAV or MP3 it was announced as, so the server did not keep it.", response.parsed_body["error"]
    assert_equal 0, Export.count
    assert_empty Dir.glob(@root.join("**/*")).select { |path| File.file?(path) }

    post exports_path, params: form(WAV, uid: OTHER_UID, name: "dusk.mp3", content_type: "audio/mpeg")
    put_slice OTHER_UID, 0, WAV
    assert_response :unprocessable_entity
  end

  test "an MP3 is kept as an MP3" do
    post exports_path, params: form(MP3, name: "dusk.mp3", content_type: "audio/mpeg")
    put_slice UID, 0, MP3

    assert_equal [ "kept", "mp3" ], response.parsed_body.values_at("status", "format")
    get audio_export_path(UID)
    assert_equal "audio/mpeg", response.media_type
    assert_equal MP3, response.body
  end

  test "an announcement with something wrong in it is refused in a sentence and keeps nothing" do
    { { uid: "no" } => "Uid is not an export's id",
      { name: "../dusk.wav" } => "Name must be the name of a .wav or .mp3 file",
      { name: "dusk.txt" } => "Name must be the name of a .wav or .mp3 file",
      { name: "dusk.mp3" } => "Name must end in .wav",
      { content_type: "text/plain" } => "Content type must be audio/wav or audio/mpeg",
      { byte_size: 12 } => "Byte size must be a whole number of bytes, 1 KB or more",
      { duration: 0 } => "Duration must be a length in seconds, above zero and under two hours",
      { lufs: "loud" } => "Lufs must be a level in decibels",
      { piece: "a\nb" } => "Piece must be one line of plain text"
    }.each do |wrong, sentence|
      assert_no_difference -> { Export.count } do
        post exports_path, params: form(WAV, **wrong)
      end
      assert_response :unprocessable_entity, wrong.inspect
      assert_equal sentence, response.parsed_body["error"]
    end
  end

  test "a file larger than the account may keep, or one the disk has no room for, is refused before a byte is sent" do
    post exports_path, params: form(WAV, byte_size: Export::FILE_BYTE_LIMIT + 1)
    assert_response :unprocessable_entity
    assert_equal "This file is 1200.1 MB, and an export kept in the account can be 1200 MB at most.", response.parsed_body["error"]
    assert_equal LIMITS, response.parsed_body["limits"]

    Export.headroom = 1.exabyte
    post exports_path, params: form(WAV)
    assert_response :insufficient_storage
    assert_equal Export::NO_DISK_ROOM, response.parsed_body["error"]
    assert_equal 0, Export.count
  end

  test "an account that is full is told the numbers and what makes room, and a deleted export makes it" do
    keep
    full = Export::BYTE_LIMIT - WAV.bytesize - 1_000
    @user.exports.create!(uid: "an-older-export", name: "old.wav", content_type: "audio/wav", byte_size: 2_000, duration: 1)
      .update_columns(byte_size: full)

    post exports_path, params: form(MP3, uid: OTHER_UID, name: "dusk.mp3", content_type: "audio/mpeg")
    assert_response :unprocessable_entity
    assert_equal "This file is 0.1 MB, and your account has 0 MB left of the 5120 MB of exports it can hold. Delete one to make room for it.",
      response.parsed_body["error"]
    assert_equal({ "files" => 2, "bytes" => Export::BYTE_LIMIT - 1_000 }, response.parsed_body["used"])

    delete export_path(UID)
    post exports_path, params: form(MP3, uid: OTHER_UID, name: "dusk.mp3", content_type: "audio/mpeg")
    assert_response :created
  end

  test "an export is deleted with its audio, and the answer is the list without it" do
    export = keep
    path = ActiveStorage::Blob.service.path_for(export.audio.key)

    perform_enqueued_jobs { delete export_path(UID) }

    assert_response :success
    assert_equal [], response.parsed_body["exports"]
    assert_equal({ "files" => 0, "bytes" => 0 }, response.parsed_body["used"])
    assert_not File.exist?(path)

    get audio_export_path(UID)
    assert_response :not_found
    assert_equal NOT_THERE, response.parsed_body["error"]
  end

  test "an export that is still arriving is not handed back, and deleted takes its arriving file with it" do
    announce
    put_slice UID, 0, WAV.byteslice(0, 20_000)
    staged = Export.sole.staged_path

    get audio_export_path(UID)
    assert_response :conflict
    assert_equal "That export is still arriving.", response.parsed_body["error"]

    delete export_path(UID)
    assert_not File.exist?(staged)

    put_slice UID, 20_000, WAV.byteslice(20_000..)
    assert_response :not_found
    assert_equal GONE, response.parsed_body["error"]
  end

  test "another account's export is not listed, handed back, added to or deleted" do
    keep
    sign_in_as(users(:other))

    get exports_path
    assert_equal [], response.parsed_body["exports"]

    get audio_export_path(UID)
    assert_response :not_found
    put_slice UID, 0, WAV
    assert_response :not_found
    assert_no_difference -> { Export.count } do
      delete export_path(UID)
    end
    assert_response :not_found

    # The same uid is theirs to use for a file of their own.
    post exports_path, params: form(MP3, name: "theirs.mp3", content_type: "audio/mpeg")
    assert_response :created
  end

  test "an export left half sent for an hour is removed the next time anyone announces one" do
    announce
    put_slice UID, 0, WAV.byteslice(0, 20_000)
    staged = Export.sole.staged_path

    travel 61.minutes do
      sign_in_as(users(:other))
      post exports_path, params: form(MP3, uid: OTHER_UID, name: "theirs.mp3", content_type: "audio/mpeg")
    end

    assert_equal [ OTHER_UID ], Export.pluck(:uid)
    assert_not File.exist?(staged)
  end

  test "the desktop app asks with its token, and needs no forgery token for it" do
    sign_out
    bearer = { "Authorization" => "Bearer #{@user.sessions.create!.device_token}" }

    with_forgery_protection do
      post exports_path, params: form(WAV), headers: bearer
      assert_response :created
      put audio_export_path(UID, offset: 0), params: WAV, headers: OCTETS.merge(bearer)
      assert_equal "kept", response.parsed_body["status"]
      get audio_export_path(UID), headers: bearer
      assert_equal WAV, response.body
      delete export_path(UID), headers: bearer
      assert_response :success
    end
  end

  test "an account that goes takes its exports and their audio with it" do
    export = keep
    path = ActiveStorage::Blob.service.path_for(export.audio.key)

    perform_enqueued_jobs { @user.destroy! }

    assert_equal 0, Export.count
    assert_not File.exist?(path)
  end

  # With an object store set up ----------------------------------------------------------

  test "with an object store, a kept export's audio is in the store, off the disk, and handed back from there in parts" do
    export = with_an_object_store { keep }

    assert_equal "far", export.audio.blob.service_name
    assert_not File.exist?(export.staged_path)
    assert_not File.exist?(ActiveStorage::Blob.service.path_for(export.audio.key))

    get audio_export_path(UID)
    assert_response :success
    assert_equal WAV, response.body
    assert_equal WAV.bytesize.to_s, response.headers["Content-Length"]
    assert_match(/\Aattachment; filename="dusk\.wav"/, response.headers["Content-Disposition"])

    get audio_export_path(UID), headers: { "Range" => "bytes=1000-1999" }
    assert_response :partial_content
    assert_equal WAV.byteslice(1000, 1000), response.body
  end

  test "a store that cannot be reached at the last byte keeps the file here, and the next ask hands it on" do
    with_an_object_store do
      announce

      while_the_store_is_out_of_reach do
        put_slice UID, 0, WAV
        assert_response :insufficient_storage
        assert_equal AccountEndpoint::NOT_STORED, response.parsed_body["error"]
      end

      export = Export.sole
      assert_not export.kept?
      assert_equal WAV.bytesize, export.bytes_received
      assert_equal WAV, File.binread(export.staged_path)
      assert_equal 0, ActiveStorage::Blob.count
      get exports_path
      assert_equal [], response.parsed_body["exports"]

      # The page sends its last slice again, having heard no good answer to it.
      put_slice UID, 0, WAV
      assert_response :success
      assert_equal "kept", response.parsed_body["status"]
      assert_not File.exist?(export.staged_path)
      get audio_export_path(UID)
      assert_equal WAV, response.body
    end
  end

  test "an export that was all here and never handed on is handed on when it is announced again" do
    with_an_object_store do
      announce
      while_the_store_is_out_of_reach { put_slice UID, 0, WAV }

      post exports_path, params: form(WAV)

      assert_response :ok
      assert_equal "kept", response.parsed_body["status"]
      assert_equal 1, ActiveStorage::Blob.count
    end
  end

  test "an export that went to the store is out of reach, and says so, while the store's settings are not all there" do
    export = with_an_object_store { keep }
    # As the row stands on a server whose store is R2, started again with only some of its settings, or none.
    export.audio.blob.update_column :service_name, "r2"

    get audio_export_path(UID)

    assert_response :service_unavailable
    assert_equal ObjectStore::UNREACHABLE, response.parsed_body["error"]
  end

  test "an export deleted from the account is removed from the store" do
    export = with_an_object_store { keep }
    service, key = export.audio.service, export.audio.key

    perform_enqueued_jobs { delete export_path(UID) }

    assert_not service.exist?(key)
  end

  private
    def form(bytes = WAV, **values)
      { uid: UID, name: "dusk.wav", content_type: "audio/wav", byte_size: bytes.bytesize, duration: 61.5 }.merge(values)
    end

    def announce(**values)
      post exports_path, params: form(**values)
      assert_response :created
    end

    def put_slice(uid, offset, bytes)
      put audio_export_path(uid, offset: offset), params: bytes, headers: OCTETS
    end

    # An export kept whole, announced and sent as the page does it.
    def keep(uid = UID, bytes = WAV, **values)
      post exports_path, params: form(bytes, uid: uid, **values)
      put_slice uid, 0, bytes
      assert_equal "kept", response.parsed_body["status"]

      # The account of setup, not Current's: what a test keeps there is gone when a request clears it.
      Export.find_by!(uid: uid, user: @user)
    end

    def with_forgery_protection
      held = ActionController::Base.allow_forgery_protection
      ActionController::Base.allow_forgery_protection = true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = held
    end
end
