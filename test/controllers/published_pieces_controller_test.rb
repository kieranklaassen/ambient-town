require "test_helper"

class PublishedPiecesControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  # A slice of a piece's file goes as raw bytes.
  OCTETS = { "CONTENT_TYPE" => "application/octet-stream" }.freeze
  # The page asks with `fetch` and says what it reads.
  FETCHED = { "Accept" => "application/json" }.freeze

  # The first four bytes are the ones the page's own encoder writes (app/frontend/audio/mp3.ts,
  # 320 kbps). The rest are no valid text in any encoding, more than one read's worth of them.
  MP3 = ("\xFF\xFB\xE0\x64".b + Random.new(41).bytes(49_996)).freeze
  OTHER_MP3 = ("\xFF\xFB\xE4\x64".b + Random.new(42).bytes(29_996)).freeze
  WAV = ("RIFF".b + Random.new(43).bytes(49_996)).freeze
  # A piece as Ambient Town saves one is a zip, and begins as a zip does (app/frontend/pages/live/zip.ts).
  AMBIENT = ("PK\x03\x04".b + Random.new(46).bytes(39_996)).freeze
  # A picture by its first bytes, as Active Storage reads them.
  JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(44).bytes(3_000)).freeze
  SMALL_JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(45).bytes(1_000)).freeze

  UID = "2f1c9d0a-7b6e-4c35-9a41-5d8e3b7c6f10".freeze
  OTHER_UID = "9b8a7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d".freeze
  THIRD_UID = "5e4d3c2b-1a09-4f8e-9d7c-6b5a4f3e2d1c".freeze

  LIMITS = { "pieces" => 20, "bytes" => 262_144_000, "piece_bytes" => 62_914_560 }.freeze

  SIGNED_OUT = "Sign in to publish a piece."
  TOO_MANY = "Too many publishes. Wait a moment and try again."
  NO_LENGTH = "A slice is sent with its length, and is 8 MB at most."
  TOO_MUCH = "That is more than this piece was announced with. Publish it again."
  NOT_AN_MP3 = "The audio that arrived is not an MP3, so the server did not keep it. Publish the piece again."
  NOT_A_PIECE = "What arrived is not a piece as Ambient Town saves one, so the server did not keep it. Publish the piece again."
  GAVE_WAY = "This publish is no longer on the server: another one took its place, or it went too long without the rest of it. " \
    "Press Publish to send the piece again."
  NOT_THERE = "That piece is not among your published pieces. It may have been taken down already."
  AUDIO_ALONE = "This piece was announced as audio, and has no file but its audio. Publish the piece again."
  COVER_NOT_STORED = "The server could not store the piece's cover, so the piece is not in your account. Try again."

  # Each test keeps its files in a directory of its own: the workers run side by side.
  setup do
    @user = users(:owner)
    @held_root, @held_headroom = PublishedPiece.root, PublishedPiece.headroom
    PublishedPiece.root = @root = Pathname(Dir.mktmpdir("published", Rails.root.join("tmp")))
    sign_in_as(@user)
  end

  teardown do
    FileUtils.rm_rf @root
    PublishedPiece.root, PublishedPiece.headroom = @held_root, @held_headroom
  end

  test "signed out, every action says so as JSON in this feature's own words, and nothing is kept or removed" do
    piece = publish
    sign_out

    [ -> { get published_pieces_path },
      -> { post published_pieces_path, params: form(uid: OTHER_UID) },
      -> { put_slice OTHER_UID, 0, MP3 },
      -> { put_piece OTHER_UID, 0, AMBIENT },
      -> { delete published_piece_path(UID) }
    ].each do |ask|
      ask.call

      assert_response :unauthorized
      assert_equal({ "error" => SIGNED_OUT }, response.parsed_body)
    end

    assert_equal [ piece ], PublishedPiece.all.to_a
  end

  test "with early access on, a browser that was not let in is told so as JSON, as at the account's other endpoints" do
    piece = publish
    sign_out

    with_early_access do
      [ -> { get published_pieces_path, headers: FETCHED },
        -> { post published_pieces_path, params: form(uid: OTHER_UID), headers: FETCHED },
        -> { put audio_published_piece_path(OTHER_UID, offset: 0), params: MP3, headers: OCTETS.merge(FETCHED) },
        -> { put piece_published_piece_path(OTHER_UID, offset: 0), params: AMBIENT, headers: OCTETS.merge(FETCHED) },
        -> { delete published_piece_path(UID), headers: FETCHED }
      ].each do |ask|
        ask.call

        assert_response :forbidden
        assert_equal({ "error" => EarlyAccessGate::LOCKED }, response.parsed_body)
      end
    end

    assert_equal [ piece ], PublishedPiece.all.to_a
  end

  test "the desktop app's token publishes as the cookie does: past early access and the forgery check, with no cookie" do
    sign_out
    post device_path, params: { email_address: @user.email_address, password: "password" }, as: :json
    device = { "Authorization" => "Bearer #{response.parsed_body["token"]}" }
    cookies.delete("session_id")

    with_early_access do
      with_forgery_protection do
        post published_pieces_path, params: form(cover: jpeg, cover_small: jpeg(SMALL_JPEG)), headers: device.merge(FETCHED)
        assert_response :created
        assert_equal "receiving", response.parsed_body["status"]

        put audio_published_piece_path(UID, offset: 0), params: MP3, headers: device.merge(OCTETS)
        assert_response :success
        assert_equal "published", response.parsed_body["status"]

        get published_pieces_path, headers: device.merge(FETCHED)
        assert_response :success
        listed = response.parsed_body
        assert_equal [ UID ], listed["pieces"].pluck("uid")
        # Whole addresses, since the app is at none of the site's.
        assert_equal public_pieces_url, listed["place"]
        assert listed["pieces"].first["address"].start_with?("#{public_pieces_url}/"), listed["pieces"].first["address"]

        # Without the token nothing of it is reached: no cookie was set on the way, so the forgery check stops it.
        delete published_piece_path(UID), headers: FETCHED
        assert_response :unprocessable_entity
        assert_equal 1, PublishedPiece.count

        delete published_piece_path(UID), headers: device.merge(FETCHED)
        assert_response :success
        assert_equal [], response.parsed_body["pieces"]
      end
    end

    assert_equal 0, PublishedPiece.count
  end

  test "the desktop app's token publishes a piece as both: its own file and its audio, each at its address" do
    sign_out
    post device_path, params: { email_address: @user.email_address, password: "password" }, as: :json
    device = { "Authorization" => "Bearer #{response.parsed_body["token"]}" }
    cookies.delete("session_id")

    with_early_access do
      with_forgery_protection do
        post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: MP3.bytesize), headers: device.merge(FETCHED)
        assert_response :created

        put piece_published_piece_path(UID, offset: 0), params: AMBIENT, headers: device.merge(OCTETS)
        assert_response :success
        assert_equal [ "receiving", AMBIENT.bytesize ], response.parsed_body.values_at("status", "bytes_received")

        # The piece's own file is no more reached without the token than its audio is.
        put audio_published_piece_path(UID, offset: 0), params: MP3, headers: OCTETS
        assert_response :unprocessable_entity

        put audio_published_piece_path(UID, offset: 0), params: MP3, headers: device.merge(OCTETS)
        assert_response :success
        assert_equal [ "published", "playable", MP3.bytesize ], response.parsed_body.values_at("status", "kind", "audio_bytes_received")

        piece = PublishedPiece.sole
        assert_equal [ AMBIENT, MP3 ], [ File.binread(piece.path), File.binread(piece.audio_path) ]

        delete published_piece_path(UID), headers: device.merge(FETCHED)
        assert_response :success
        assert_not File.exist?(piece.path)
        assert_not File.exist?(piece.audio_path)
      end
    end

    assert_equal 0, PublishedPiece.count
  end

  test "a piece announced and sent in two slices is published, and the list then has it at its address with 1 of 20 used" do
    travel_to Time.utc(2026, 10, 7, 1, 2, 3)

    post published_pieces_path, params: form(cover: jpeg, cover_small: jpeg(SMALL_JPEG))
    assert_response :created
    piece = PublishedPiece.sole
    announced = { "uid" => UID, "kind" => "audio", "status" => "receiving", "title" => "Low tide", "duration" => 361.2,
                  "byte_size" => 50_000, "bytes_received" => 0, "audio_byte_size" => nil, "audio_bytes_received" => 0,
                  "published_at" => nil, "published_on" => nil, "address" => "http://www.example.com#{public_piece_path(piece.slug)}" }
    assert_equal announced, response.parsed_body
    assert_equal [ @user, "Two sounds.\nRecorded at dusk.", [ "ambient", "tape loop" ], [ 0, 40, 100, 12 ] ],
      [ piece.user, piece.description, piece.tags, piece.wave ]
    assert_equal [ JPEG, SMALL_JPEG ], [ piece.cover.download, piece.cover_small.download ]

    get published_pieces_path
    assert_equal [ [], { "pieces" => 0, "bytes" => 0 } ], response.parsed_body.values_at("pieces", "used")

    put_slice UID, 0, MP3[0, 20_000]
    assert_response :ok
    assert_equal announced.merge("bytes_received" => 20_000), response.parsed_body

    put_slice UID, 20_000, MP3[20_000..]
    assert_response :ok
    published = announced.merge("status" => "published", "bytes_received" => 50_000, "published_at" => "2026-10-07T01:02:03Z",
      "published_on" => "7 October 2026")
    assert_equal published, response.parsed_body
    assert_equal MP3, File.binread(piece.path)

    get published_pieces_path
    assert_response :success
    assert_equal({ "pieces" => [ published ], "limits" => LIMITS, "used" => { "pieces" => 1, "bytes" => 50_000 },
                   "place" => "http://www.example.com#{public_pieces_path}", "name" => "Sam" }, response.parsed_body)
  end

  test "a playable piece is announced with its kind and sent as audio is, and the list says which kind each piece is" do
    travel_to Time.utc(2026, 10, 8, 17, 0, 0)
    publish
    travel 1.minute

    # The page sends the length of the piece's loop, and no wave at all.
    post published_pieces_path, params: form(AMBIENT, uid: OTHER_UID, kind: "playable", duration: 32).except(:wave)
    assert_response :created
    piece = PublishedPiece.find_by!(uid: OTHER_UID)
    announced = { "uid" => OTHER_UID, "kind" => "playable", "status" => "receiving", "title" => "Low tide", "duration" => 32.0,
                  "byte_size" => 40_000, "bytes_received" => 0, "audio_byte_size" => nil, "audio_bytes_received" => 0,
                  "published_at" => nil, "published_on" => nil, "address" => "http://www.example.com#{public_piece_path(piece.slug)}" }
    assert_equal announced, response.parsed_body
    assert_equal [ "playable", [] ], [ piece.kind, piece.wave ]

    put_slice OTHER_UID, 0, AMBIENT[0, 15_000]
    assert_response :ok
    assert_equal announced.merge("bytes_received" => 15_000), response.parsed_body

    put_slice OTHER_UID, 30_000, AMBIENT[30_000..]
    assert_response :conflict
    assert_equal 15_000, response.parsed_body["bytes_received"]

    put_slice OTHER_UID, 15_000, AMBIENT[15_000..]
    assert_response :ok
    assert_equal announced.merge("status" => "published", "bytes_received" => 40_000, "published_at" => "2026-10-08T17:01:00Z",
      "published_on" => "8 October 2026"), response.parsed_body
    assert_equal AMBIENT, File.binread(piece.path)
    assert_equal ".ambient", piece.path.extname

    get published_pieces_path
    assert_response :success
    assert_equal [ [ OTHER_UID, "playable" ], [ UID, "audio" ] ], response.parsed_body["pieces"].map { |listed| listed.values_at("uid", "kind") }
    assert_equal({ "pieces" => 2, "bytes" => 90_000 }, response.parsed_body["used"])
  end

  test "a playable piece announced with audio beside it is two files, each put at its own address, and the last byte of the second publishes it" do
    travel_to Time.utc(2026, 10, 8, 21, 0, 0)

    post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: MP3.bytesize)
    assert_response :created
    piece = PublishedPiece.sole
    announced = { "uid" => UID, "kind" => "playable", "status" => "receiving", "title" => "Low tide", "duration" => 361.2,
                  "byte_size" => 40_000, "bytes_received" => 0, "audio_byte_size" => 50_000, "audio_bytes_received" => 0,
                  "published_at" => nil, "published_on" => nil, "address" => "http://www.example.com#{public_piece_path(piece.slug)}" }
    assert_equal announced, response.parsed_body

    put_piece UID, 0, AMBIENT[0, 15_000]
    assert_response :ok
    assert_equal announced.merge("bytes_received" => 15_000), response.parsed_body

    put_slice UID, 0, MP3[0, 20_000]
    assert_response :ok
    assert_equal announced.merge("bytes_received" => 15_000, "audio_bytes_received" => 20_000), response.parsed_body

    # The piece's own file is whole after this, and the piece is not public: its audio is still to come.
    put_piece UID, 15_000, AMBIENT[15_000..]
    assert_response :ok
    assert_equal announced.merge("bytes_received" => 40_000, "audio_bytes_received" => 20_000), response.parsed_body
    assert_equal AMBIENT, File.binread(piece.path)

    get published_pieces_path
    assert_equal [ [], { "pieces" => 0, "bytes" => 0 } ], response.parsed_body.values_at("pieces", "used")

    travel 1.minute
    put_slice UID, 20_000, MP3[20_000..]
    assert_response :ok
    published = announced.merge("status" => "published", "bytes_received" => 40_000, "audio_bytes_received" => 50_000,
      "published_at" => "2026-10-08T21:01:00Z", "published_on" => "8 October 2026")
    assert_equal published, response.parsed_body
    assert_equal [ AMBIENT, MP3 ], [ File.binread(piece.path), File.binread(piece.audio_path) ]
    assert_equal [ ".ambient", ".mp3" ], [ piece.path.extname, piece.audio_path.extname ]

    get published_pieces_path
    assert_response :success
    assert_equal({ "pieces" => [ published ], "limits" => LIMITS, "used" => { "pieces" => 1, "bytes" => 90_000 },
                   "place" => "http://www.example.com#{public_pieces_path}", "name" => "Sam" }, response.parsed_body)
  end

  test "the audio beside a piece may come first: whole, it leaves the piece arriving, and the last byte of the piece's own file publishes it" do
    travel_to Time.utc(2026, 10, 8, 21, 0, 0)
    post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: MP3.bytesize)
    piece = PublishedPiece.sole

    put_slice UID, 0, MP3
    assert_response :ok
    assert_equal [ "playable", "receiving", 0, 50_000, nil ],
      response.parsed_body.values_at("kind", "status", "bytes_received", "audio_bytes_received", "published_at")
    assert_equal MP3, File.binread(piece.audio_path)
    assert_not File.exist?(piece.path)

    get published_pieces_path
    assert_equal [ [], { "pieces" => 0, "bytes" => 0 } ], response.parsed_body.values_at("pieces", "used")

    put_piece UID, 0, AMBIENT
    assert_response :ok
    assert_equal [ "playable", "published", 40_000, 50_000, "2026-10-08T21:00:00Z" ],
      response.parsed_body.values_at("kind", "status", "bytes_received", "audio_bytes_received", "published_at")
    assert_equal [ AMBIENT, MP3 ], [ File.binread(piece.path), File.binread(piece.audio_path) ]

    get published_pieces_path
    assert_equal [ [ UID, "playable", 40_000, 50_000 ] ],
      response.parsed_body["pieces"].map { |listed| listed.values_at("uid", "kind", "byte_size", "audio_byte_size") }
    assert_equal({ "pieces" => 1, "bytes" => 90_000 }, response.parsed_body["used"])
  end

  test "a playable piece announced with no audio is put at the audio's address, as a page from before sends it, or at the piece's own" do
    post published_pieces_path, params: form(AMBIENT, kind: "playable")
    assert_response :created
    assert_nil response.parsed_body.fetch("audio_byte_size")
    piece = PublishedPiece.sole

    put_slice UID, 0, AMBIENT[0, 15_000]
    assert_response :ok
    assert_equal [ "receiving", 15_000, 0 ], response.parsed_body.values_at("status", "bytes_received", "audio_bytes_received")

    put_piece UID, 15_000, AMBIENT[15_000..]
    assert_response :ok
    assert_equal [ "published", 40_000, 0 ], response.parsed_body.values_at("status", "bytes_received", "audio_bytes_received")
    assert_equal AMBIENT, File.binread(piece.path)
    assert_equal [ "#{piece.id}.ambient" ], piece.path.dirname.children.map { |file| file.basename.to_s }

    post published_pieces_path, params: form(AMBIENT, uid: OTHER_UID, kind: "playable")
    put_piece OTHER_UID, 0, AMBIENT
    assert_response :ok
    assert_equal [ OTHER_UID, "published", 40_000 ], response.parsed_body.values_at("uid", "status", "bytes_received")
    assert_equal AMBIENT, File.binread(PublishedPiece.find_by!(uid: OTHER_UID).path)
  end

  test "an audio piece has no file but its audio: a slice put at the piece's own address is refused in a sentence, and the piece is as it was" do
    post published_pieces_path, params: form
    put_slice UID, 0, MP3[0, 20_000]

    { 20_000 => MP3[20_000..], 0 => AMBIENT }.each do |offset, bytes|
      put_piece UID, offset, bytes

      assert_response :unprocessable_entity
      assert_equal({ "error" => AUDIO_ALONE }, response.parsed_body)
    end

    assert_equal AUDIO_ALONE, PublishedPiecesController::AUDIO_ALONE
    assert_equal [ "receiving", 20_000 ], [ PublishedPiece.sole.status, PublishedPiece.sole.bytes_received ]
    assert_equal MP3[0, 20_000], File.binread(PublishedPiece.sole.path)
    assert_equal [ "#{PublishedPiece.sole.id}.mp3" ], PublishedPiece.sole.path.dirname.children.map { |file| file.basename.to_s }

    put_slice UID, 20_000, MP3[20_000..]
    assert_equal "published", response.parsed_body["status"]

    put_piece UID, 0, MP3
    assert_response :unprocessable_entity
    assert_equal({ "error" => AUDIO_ALONE }, response.parsed_body)
    assert_equal MP3, File.binread(PublishedPiece.sole.path)
  end

  test "an announcement of audio beside an audio piece, or of less than 1 KB of it, is refused in words, and an empty size is none" do
    [ form(audio_byte_size: MP3.bytesize), form(kind: "audio", audio_byte_size: MP3.bytesize) ].each do |announcement|
      post published_pieces_path, params: announcement

      assert_response :unprocessable_entity
      assert_equal({ "error" => "Audio byte size is for a playable piece: an audio piece is its own audio" }, response.parsed_body)
    end

    [ 1023, "many" ].each do |size|
      post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: size)

      assert_response :unprocessable_entity, size.to_s
      assert_equal({ "error" => "Audio byte size must be a whole number of bytes, 1 KB or more" }, response.parsed_body, size.to_s)
    end

    assert_equal 0, PublishedPiece.count
    assert_empty @root.children

    post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: "")
    assert_response :created
    assert_equal [ "playable", nil, 0 ], response.parsed_body.values_at("kind", "audio_byte_size", "audio_bytes_received")
  end

  test "an announcement that names a kind the server does not know is refused in words, and nothing is kept" do
    [ "video", "Playable", "" ].each do |kind|
      post published_pieces_path, params: form(kind: kind)

      assert_response :unprocessable_entity, kind
      assert_equal({ "error" => "Kind is audio or playable" }, response.parsed_body, kind)
    end

    assert_equal 0, PublishedPiece.count
    assert_empty @root.children
  end

  test "announcing twice with one uid makes one piece, and the answer says how much of it the server holds" do
    post published_pieces_path, params: form
    put_slice UID, 0, MP3[0, 20_000]

    assert_no_difference -> { PublishedPiece.count } do
      post published_pieces_path, params: form(title: "Another title")
    end

    assert_response :ok
    assert_equal [ UID, "Low tide", "receiving", 20_000 ], response.parsed_body.values_at("uid", "title", "status", "bytes_received")
  end

  test "an account that is full, and a piece that is too large, are refused with the numbers, the limits and what is used" do
    20.times { published_row }

    post published_pieces_path, params: form
    assert_response :unprocessable_entity
    assert_match(/20 published pieces, and 20 is the most/, response.parsed_body["error"])
    assert_match(/Take one down/, response.parsed_body["error"])
    assert_equal [ LIMITS, { "pieces" => 20, "bytes" => 40_000 } ], response.parsed_body.values_at("limits", "used")

    post published_pieces_path, params: form(byte_size: 62_914_561)
    assert_response :unprocessable_entity
    assert_match(/60 MB at most, which is about 26 minutes/, response.parsed_body["error"])
    assert_equal [ LIMITS, { "pieces" => 20, "bytes" => 40_000 } ], response.parsed_body.values_at("limits", "used")

    post published_pieces_path, params: form(byte_size: 62_914_561, kind: "playable")
    assert_response :unprocessable_entity
    assert_equal "This piece is 60.1 MB, and a piece can be 60 MB at most. Its recordings and audio files are what make it that large.",
      response.parsed_body["error"]
    assert_equal [ LIMITS, { "pieces" => 20, "bytes" => 40_000 } ], response.parsed_body.values_at("limits", "used")

    assert_equal 20, PublishedPiece.count
  end

  test "a refusal for want of room counts the piece's two files together, and so does what the account is said to use" do
    4.times { published_row kind: "playable", byte_size: 35.megabytes, audio_byte_size: 25.megabytes }
    used = { "pieces" => 4, "bytes" => 240.megabytes }

    # Each of the two files alone is one a piece may be.
    post published_pieces_path, params: form(kind: "playable", byte_size: 40.megabytes, audio_byte_size: 20.megabytes + 1)
    assert_response :unprocessable_entity
    assert_equal "This piece is 60.1 MB, and a piece can be 60 MB at most. " \
                 "Its recordings and audio files are what make it that large, with the audio published beside it.",
      response.parsed_body["error"]
    assert_equal [ LIMITS, used ], response.parsed_body.values_at("limits", "used")

    post published_pieces_path, params: form(kind: "playable", byte_size: 6.megabytes, audio_byte_size: 5.megabytes)
    assert_response :unprocessable_entity
    assert_equal "This piece is 11 MB, and your account has 10 MB left of the 250 MB it can hold. Take a piece down to make room for it.",
      response.parsed_body["error"]
    assert_equal [ LIMITS, used ], response.parsed_body.values_at("limits", "used")
    assert_equal 4, PublishedPiece.count

    post published_pieces_path, params: form(kind: "playable", byte_size: 5.megabytes, audio_byte_size: 5.megabytes)
    assert_response :created

    get published_pieces_path
    assert_equal [ LIMITS, used ], response.parsed_body.values_at("limits", "used")
    assert_equal [ [ 35.megabytes, 25.megabytes ] ] * 4,
      response.parsed_body["pieces"].map { |listed| listed.values_at("byte_size", "audio_byte_size") }
  end

  test "a piece of two files the server's disk has too little room for is refused before a byte is sent, though one of them would fit" do
    free = PublishedPiece.headroom + AMBIENT.bytesize + MP3.bytesize - 1

    with_free_bytes(free) do
      post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: MP3.bytesize)

      assert_response :insufficient_storage
      assert_equal({ "error" => PublishedPiece::NO_DISK_ROOM }, response.parsed_body)
      assert_equal 0, PublishedPiece.count

      post published_pieces_path, params: form(AMBIENT, kind: "playable")
      assert_response :created
    end
  end

  test "an account with no name is refused in a sentence that says where the name is set, and its list says it has none" do
    @user.update_columns(name: nil)

    post published_pieces_path, params: form
    assert_response :unprocessable_entity
    assert_equal [ "error" ], response.parsed_body.keys
    assert_match(/your account has none yet. Give it one under Your name in Settings/, response.parsed_body["error"])
    assert_equal 0, PublishedPiece.count

    get published_pieces_path
    assert_nil response.parsed_body.fetch("name")
  end

  test "an announcement with something wrong in it is refused in words, naming the field" do
    post published_pieces_path, params: form(title: " ", duration: 0)

    assert_response :unprocessable_entity
    assert_equal [ "error" ], response.parsed_body.keys
    assert_match(/Title can't be blank/, response.parsed_body["error"])
    assert_match(/Duration must be a length in seconds/, response.parsed_body["error"])
    assert_equal 0, PublishedPiece.count
  end

  test "a cover that is no file is no cover" do
    post published_pieces_path, params: form(cover: "cover.jpg", cover_small: jpeg(SMALL_JPEG))

    assert_response :created
    assert_not PublishedPiece.sole.cover.attached?
    assert_equal SMALL_JPEG, PublishedPiece.sole.cover_small.download
  end

  test "a piece the server's disk has too little room for is refused before a byte is sent" do
    PublishedPiece.headroom = 1.exabyte

    post published_pieces_path, params: form

    assert_response :insufficient_storage
    assert_equal [ "error" ], response.parsed_body.keys
    assert_match(/disk has no room/, response.parsed_body["error"])
    assert_equal 0, PublishedPiece.count
  end

  test "a piece whose covers the disk would not take is not in the account, and is taken when announced again" do
    while_the_disk_takes_no_picture do
      post published_pieces_path, params: form(cover: jpeg, cover_small: jpeg(SMALL_JPEG))

      assert_response :insufficient_storage
      assert_equal({ "error" => COVER_NOT_STORED }, response.parsed_body)
      assert_equal 0, PublishedPiece.count
    end

    post published_pieces_path, params: form(cover: jpeg, cover_small: jpeg(SMALL_JPEG))
    assert_response :created
    assert_equal JPEG, PublishedPiece.sole.cover.download
  end

  test "a slice out of step is told where to carry on, and one sent twice is taken as written" do
    post published_pieces_path, params: form
    put_slice UID, 0, MP3[0, 20_000]

    { 30_000 => 10_000, 10_000 => 20_000 }.each do |offset, length|
      put_slice UID, offset, MP3[offset, length]

      assert_response :conflict
      assert_equal({ "error" => "The server has 20000 bytes of this file. Carry on from there.", "bytes_received" => 20_000 },
        response.parsed_body)
    end

    put_slice UID, 0, MP3[0, 20_000]
    assert_response :ok
    assert_equal [ "receiving", 20_000 ], response.parsed_body.values_at("status", "bytes_received")
    assert_equal MP3[0, 20_000], File.binread(PublishedPiece.sole.path)
  end

  test "a slice with no bytes, one over 8 MB and one that would pass the announced size are refused, and nothing is counted" do
    post published_pieces_path, params: form(byte_size: 9_437_184)

    put_slice UID, 0, ""
    assert_response :unprocessable_entity
    assert_equal({ "error" => NO_LENGTH }, response.parsed_body)

    put_slice UID, 0, MP3[0, 4] + "\0".b * 8_388_605
    assert_response :unprocessable_entity
    assert_equal({ "error" => NO_LENGTH }, response.parsed_body)

    put_slice UID, 9_437_180, MP3[0, 5]
    assert_response :unprocessable_entity
    assert_equal({ "error" => TOO_MUCH }, response.parsed_body)

    assert_equal 0, PublishedPiece.sole.bytes_received
    assert_not File.exist?(PublishedPiece.sole.path)
  end

  test "a slice of either file that is out of step is told how much of that file the server has, and one sent twice is taken as written" do
    post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: MP3.bytesize)
    put_piece UID, 0, AMBIENT[0, 15_000]
    put_slice UID, 0, MP3[0, 20_000]
    piece = PublishedPiece.sole

    # Each is sent from where the other file stands.
    put_piece UID, 20_000, AMBIENT[20_000, 10_000]
    assert_response :conflict
    assert_equal({ "error" => "The server has 15000 bytes of this file. Carry on from there.", "bytes_received" => 15_000 },
      response.parsed_body)

    put_slice UID, 15_000, MP3[15_000, 10_000]
    assert_response :conflict
    assert_equal({ "error" => "The server has 20000 bytes of this file. Carry on from there.", "bytes_received" => 20_000 },
      response.parsed_body)

    put_piece UID, 0, AMBIENT[0, 15_000]
    assert_response :ok
    assert_equal [ "receiving", 15_000, 20_000 ], response.parsed_body.values_at("status", "bytes_received", "audio_bytes_received")

    put_slice UID, 0, MP3[0, 20_000]
    assert_response :ok
    assert_equal [ "receiving", 15_000, 20_000 ], response.parsed_body.values_at("status", "bytes_received", "audio_bytes_received")
    assert_equal [ AMBIENT[0, 15_000], MP3[0, 20_000] ], [ File.binread(piece.path), File.binread(piece.audio_path) ]

    put_piece UID, 15_000, AMBIENT[15_000..]
    put_slice UID, 20_000, MP3[20_000..]
    assert_equal "published", response.parsed_body["status"]

    # The last slice of each, sent again when its answer was not heard, is answered as published.
    [ -> { put_piece UID, 15_000, AMBIENT[15_000..] }, -> { put_slice UID, 20_000, MP3[20_000..] } ].each do |again|
      again.call

      assert_response :ok
      assert_equal [ "published", 40_000, 50_000 ], response.parsed_body.values_at("status", "bytes_received", "audio_bytes_received")
    end
    assert_equal [ AMBIENT, MP3 ], [ File.binread(piece.path), File.binread(piece.audio_path) ]
  end

  test "each of a piece's two files is held to the size it was announced with, and a slice with no bytes is refused at either address" do
    post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: MP3.bytesize)
    piece = PublishedPiece.sole

    [ -> { put_piece UID, 0, "" }, -> { put_slice UID, 0, "" } ].each do |empty|
      empty.call

      assert_response :unprocessable_entity
      assert_equal({ "error" => NO_LENGTH }, response.parsed_body)
    end

    # As many bytes as the audio has are too many for the piece's own file, which is the smaller.
    [ -> { put_piece UID, 0, AMBIENT + AMBIENT[0, 10_000] }, -> { put_slice UID, 0, MP3 + "more" } ].each do |over|
      over.call

      assert_response :unprocessable_entity
      assert_equal({ "error" => TOO_MUCH }, response.parsed_body)
    end

    assert_equal [ 0, 0 ], [ piece.reload.bytes_received, piece.audio_bytes_received ]
    assert_not File.exist?(piece.path)
    assert_not File.exist?(piece.audio_path)
  end

  test "a new publish takes the place of an unfinished piece of two files, whose next slice at either address is told that it gave way" do
    post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: MP3.bytesize)
    put_piece UID, 0, AMBIENT[0, 15_000]
    put_slice UID, 0, MP3[0, 20_000]
    halfway = PublishedPiece.sole.then { |piece| [ piece.path, piece.audio_path ] }
    assert halfway.all? { |file| File.exist?(file) }

    post published_pieces_path, params: form(OTHER_MP3, uid: OTHER_UID)
    assert_response :created
    assert halfway.none? { |file| File.exist?(file) }

    [ -> { put_piece UID, 15_000, AMBIENT[15_000..] }, -> { put_slice UID, 20_000, MP3[20_000..] },
      -> { put_piece THIRD_UID, 0, AMBIENT }
    ].each do |ask|
      ask.call

      assert_response :not_found
      assert_equal({ "error" => GAVE_WAY }, response.parsed_body)
    end

    assert_equal [ OTHER_UID ], PublishedPiece.pluck(:uid)
    assert halfway.none? { |file| File.exist?(file) }
  end

  test "a new publish takes the place of the unfinished one, whose next slice is told that it gave way" do
    kept = publish
    post published_pieces_path, params: form(OTHER_MP3, uid: OTHER_UID)
    put_slice OTHER_UID, 0, OTHER_MP3[0, 10_000]
    halfway = PublishedPiece.find_by!(uid: OTHER_UID).path
    assert File.exist?(halfway)

    get published_pieces_path
    assert_equal [ [ UID ], { "pieces" => 1, "bytes" => 50_000 } ], [ listed_uids, response.parsed_body["used"] ]

    travel 1.minute
    post published_pieces_path, params: form(uid: THIRD_UID)
    assert_response :created
    assert_not File.exist?(halfway)

    put_slice OTHER_UID, 10_000, OTHER_MP3[10_000..]
    assert_response :not_found
    assert_equal({ "error" => GAVE_WAY }, response.parsed_body)

    put_slice THIRD_UID, 0, MP3
    assert_equal "published", response.parsed_body["status"]

    get published_pieces_path
    assert_equal [ [ THIRD_UID, UID ], { "pieces" => 2, "bytes" => 100_000 } ], [ listed_uids, response.parsed_body["used"] ]
    assert_equal MP3, File.binread(kept.path)
  end

  test "a first slice that is not an MP3's is refused in a sentence, and the piece and its file are gone" do
    post published_pieces_path, params: form(WAV)
    path = PublishedPiece.sole.path

    put_slice UID, 0, WAV[0, 20_000]

    assert_response :unprocessable_entity
    assert_equal({ "error" => NOT_AN_MP3 }, response.parsed_body)
    assert_equal 0, PublishedPiece.count
    assert_not File.exist?(path)
  end

  test "a playable piece's first slice that is an MP3's is refused in a sentence of its own, and the piece and its file are gone" do
    post published_pieces_path, params: form(kind: "playable")
    path = PublishedPiece.sole.path

    put_slice UID, 0, MP3[0, 20_000]

    assert_response :unprocessable_entity
    assert_equal({ "error" => NOT_A_PIECE }, response.parsed_body)
    assert_equal 0, PublishedPiece.count
    assert_not File.exist?(path)

    put_slice UID, 20_000, MP3[20_000..]
    assert_response :not_found
    assert_equal({ "error" => GAVE_WAY }, response.parsed_body)
  end

  test "an audio piece's first slice that is a piece's own file is refused as no MP3, and the piece and its file are gone" do
    post published_pieces_path, params: form(AMBIENT)
    path = PublishedPiece.sole.path

    put_slice UID, 0, AMBIENT[0, 15_000]

    assert_response :unprocessable_entity
    assert_equal({ "error" => NOT_AN_MP3 }, response.parsed_body)
    assert_equal 0, PublishedPiece.count
    assert_not File.exist?(path)
  end

  test "audio beside a piece that is not an MP3 is refused in a sentence, and the piece and both of its files are gone" do
    # A WAV, and the piece's own file sent where its audio goes.
    [ WAV, AMBIENT ].each do |bytes|
      post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: bytes.bytesize)
      assert_response :created
      piece = PublishedPiece.sole
      put_piece UID, 0, AMBIENT
      assert_equal [ "receiving", 40_000 ], response.parsed_body.values_at("status", "bytes_received")
      assert_equal AMBIENT, File.binread(piece.path)

      put_slice UID, 0, bytes[0, 20_000]

      assert_response :unprocessable_entity
      assert_equal({ "error" => NOT_AN_MP3 }, response.parsed_body)
      assert_equal 0, PublishedPiece.count
      assert_not File.exist?(piece.path)
      assert_not File.exist?(piece.audio_path)

      [ -> { put_slice UID, 20_000, bytes[20_000..] }, -> { put_piece UID, 0, AMBIENT } ].each do |ask|
        ask.call

        assert_response :not_found
        assert_equal({ "error" => GAVE_WAY }, response.parsed_body)
      end
    end
  end

  test "the own file of a piece with audio beside it that is no piece is refused at its address, and the audio that had arrived is gone with it" do
    post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: MP3.bytesize)
    piece = PublishedPiece.sole
    put_slice UID, 0, MP3
    assert_equal [ "receiving", 50_000 ], response.parsed_body.values_at("status", "audio_bytes_received")
    assert_equal MP3, File.binread(piece.audio_path)

    # The audio again, sent where the piece itself goes.
    put_piece UID, 0, MP3[0, 15_000]

    assert_response :unprocessable_entity
    assert_equal({ "error" => NOT_A_PIECE }, response.parsed_body)
    assert_equal 0, PublishedPiece.count
    assert_not File.exist?(piece.path)
    assert_not File.exist?(piece.audio_path)
  end

  test "a playable piece's own file that is no piece is refused the same at the piece's own address, audio beside it or none" do
    post published_pieces_path, params: form(kind: "playable")
    path = PublishedPiece.sole.path

    put_piece UID, 0, MP3[0, 20_000]

    assert_response :unprocessable_entity
    assert_equal({ "error" => NOT_A_PIECE }, response.parsed_body)
    assert_equal 0, PublishedPiece.count
    assert_not File.exist?(path)

    put_piece UID, 20_000, MP3[20_000..]
    assert_response :not_found
    assert_equal({ "error" => GAVE_WAY }, response.parsed_body)
  end

  test "a slice the disk would not take is answered as audio that was not stored, and the piece is gone" do
    post published_pieces_path, params: form
    # As with a disk that takes nothing more: the folder the file goes in cannot be made.
    File.write @root.join(@user.id.to_s), ""

    put_slice UID, 0, MP3[0, 20_000]

    assert_response :insufficient_storage
    assert_equal({ "error" => AccountEndpoint::NOT_STORED }, response.parsed_body)
    assert_equal 0, PublishedPiece.count
  end

  test "another account's piece is not found by its uid, for a slice or to take down, and is still as it was" do
    sign_in_as(users(:other))
    published = publish
    post published_pieces_path, params: form(OTHER_MP3, uid: OTHER_UID)
    unfinished = PublishedPiece.find_by!(uid: OTHER_UID)
    sign_in_as(@user)

    put_slice OTHER_UID, 0, OTHER_MP3
    assert_response :not_found
    assert_equal({ "error" => GAVE_WAY }, response.parsed_body)

    [ UID, OTHER_UID ].each do |uid|
      delete published_piece_path(uid)

      assert_response :not_found
      assert_equal({ "error" => NOT_THERE }, response.parsed_body)
    end

    assert_equal [ published, unfinished ], users(:other).published_pieces.order(:id).to_a
    assert_equal [ "receiving", 0 ], [ unfinished.reload.status, unfinished.bytes_received ]
    assert_not File.exist?(unfinished.path)
    assert_equal MP3, File.binread(published.path)
  end

  test "another account's piece of two files is not found by its uid at either address, and is still as it was" do
    sign_in_as(users(:other))
    post published_pieces_path, params: form(AMBIENT, kind: "playable", audio_byte_size: MP3.bytesize)
    put_slice UID, 0, MP3[0, 20_000]
    unfinished = PublishedPiece.sole
    sign_in_as(@user)

    [ -> { put_piece UID, 0, AMBIENT }, -> { put_slice UID, 20_000, MP3[20_000..] } ].each do |ask|
      ask.call

      assert_response :not_found
      assert_equal({ "error" => GAVE_WAY }, response.parsed_body)
    end

    assert_equal [ "receiving", 0, 20_000 ], [ unfinished.reload.status, unfinished.bytes_received, unfinished.audio_bytes_received ]
    assert_not File.exist?(unfinished.path)
    assert_equal MP3[0, 20_000], File.binread(unfinished.audio_path)
  end

  test "taking a piece down removes it, its audio and its covers, and answers the list as it now stands" do
    travel_to Time.utc(2026, 10, 7, 1, 2, 3)
    gone = publish(cover: jpeg, cover_small: jpeg(SMALL_JPEG))
    covers = [ gone.cover.blob, gone.cover_small.blob ]
    travel 1.minute
    kept = publish(OTHER_UID, OTHER_MP3)

    perform_enqueued_jobs { delete published_piece_path(UID) }

    assert_response :ok
    listed = { "uid" => OTHER_UID, "kind" => "audio", "status" => "published", "title" => "Low tide", "duration" => 361.2,
               "byte_size" => 30_000, "bytes_received" => 30_000, "audio_byte_size" => nil, "audio_bytes_received" => 0,
               "published_at" => "2026-10-07T01:03:03Z", "published_on" => "7 October 2026",
               "address" => "http://www.example.com#{public_piece_path(kept.slug)}" }
    assert_equal({ "pieces" => [ listed ], "limits" => LIMITS, "used" => { "pieces" => 1, "bytes" => 30_000 },
                   "place" => "http://www.example.com#{public_pieces_path}", "name" => "Sam" }, response.parsed_body)
    assert_equal [ kept ], PublishedPiece.all.to_a
    assert_not File.exist?(gone.path)
    assert_equal OTHER_MP3, File.binread(kept.path)
    assert_empty ActiveStorage::Blob.where(id: covers)
    assert_not covers.any? { |cover| cover.service.exist?(cover.key) }

    delete published_piece_path(UID)
    assert_response :not_found
    assert_equal({ "error" => NOT_THERE }, response.parsed_body)
  end

  test "taking a playable piece down removes it and its file, and the audio piece beside it stays" do
    kept = publish
    gone = publish(OTHER_UID, AMBIENT, kind: "playable")
    assert_equal AMBIENT, File.binread(gone.path)

    delete published_piece_path(OTHER_UID)

    assert_response :ok
    assert_equal [ [ UID, "audio" ] ], response.parsed_body["pieces"].map { |listed| listed.values_at("uid", "kind") }
    assert_equal({ "pieces" => 1, "bytes" => 50_000 }, response.parsed_body["used"])
    assert_equal [ kept ], PublishedPiece.all.to_a
    assert_not File.exist?(gone.path)
    assert_equal [ "#{kept.id}.mp3" ], kept.path.dirname.children.map { |file| file.basename.to_s }
    assert_equal MP3, File.binread(kept.path)
  end

  test "taking a piece with audio beside it down removes it and both of its files, and what the account uses is less by both" do
    kept = publish
    gone = publish_with_audio(OTHER_UID)
    assert_equal [ AMBIENT, MP3 ], [ File.binread(gone.path), File.binread(gone.audio_path) ]

    get published_pieces_path
    assert_equal({ "pieces" => 2, "bytes" => 140_000 }, response.parsed_body["used"])

    delete published_piece_path(OTHER_UID)

    assert_response :ok
    assert_equal [ [ UID, "audio" ] ], response.parsed_body["pieces"].map { |listed| listed.values_at("uid", "kind") }
    assert_equal({ "pieces" => 1, "bytes" => 50_000 }, response.parsed_body["used"])
    assert_equal [ kept ], PublishedPiece.all.to_a
    assert_not File.exist?(gone.path)
    assert_not File.exist?(gone.audio_path)
    assert_equal [ "#{kept.id}.mp3" ], kept.path.dirname.children.map { |file| file.basename.to_s }
    assert_equal MP3, File.binread(kept.path)
  end

  test "a page of the public place is told which pieces are the visitor's own: the published ones, newest first, by slug and uid, with a token" do
    travel_to Time.utc(2026, 10, 7, 1, 2, 3)
    older = publish
    travel 1.minute
    newer = publish(OTHER_UID, AMBIENT, kind: "playable")
    post published_pieces_path, params: form(OTHER_MP3, uid: THIRD_UID)
    assert_equal "receiving", response.parsed_body["status"]

    get mine_published_pieces_path, headers: FETCHED

    assert_response :ok
    assert_equal [ { "slug" => newer.slug, "uid" => OTHER_UID }, { "slug" => older.slug, "uid" => UID } ], response.parsed_body["pieces"]
    assert_predicate response.parsed_body["token"], :present?
    assert_equal %w[ pieces token ], response.parsed_body.keys
    assert_equal "no-store", response.headers["Cache-Control"]
  end

  test "nobody is told of another account's pieces, and an account with none of its own is handed no token and no cookie" do
    publish
    sign_in_as(users(:other))

    get mine_published_pieces_path, headers: FETCHED

    assert_response :ok
    assert_equal({ "pieces" => [] }, response.parsed_body)
    assert_nil response.headers["Set-Cookie"]
    assert_equal "no-store", response.headers["Cache-Control"]
  end

  test "behind early access a stranger who asks which pieces are theirs is told the site is locked, as the page that would ask is" do
    publish
    sign_out

    with_early_access do
      get mine_published_pieces_path, headers: FETCHED

      assert_response :forbidden
      assert_equal({ "error" => EarlyAccessGate::LOCKED }, response.parsed_body)
    end
  end

  test "a visitor with no account who asks which pieces are theirs is answered with none, is sent no cookie, and the answer is not to be kept" do
    publish
    sign_out

    let_in = ->(&asked) { with_early_access { let_in_by_early_access && asked.call } }
    [ ->(&asked) { asked.call }, let_in, method(:with_forgery_protection), method(:with_owner_only) ].each do |site|
      site.call do
        get mine_published_pieces_path, headers: FETCHED

        assert_response :ok
        assert_equal({ "pieces" => [] }, response.parsed_body)
        assert_nil response.headers["Set-Cookie"]
        # Nothing keeps the answer, a stranger's either, and no other site's page is let read it.
        assert_equal "no-store", response.headers["Cache-Control"]
        assert_nil response.headers["Access-Control-Allow-Origin"]
      end
    end
  end

  test "on a site that is its owner's alone another account's sign-in is told of no pieces, as it is turned away everywhere else" do
    sign_in_as(users(:other))
    publish

    with_owner_only do
      get mine_published_pieces_path, headers: FETCHED

      assert_response :ok
      assert_equal({ "pieces" => [] }, response.parsed_body)
    end
  end

  test "where forged requests are refused, the token a page was handed takes its piece down, and a take-down without it is refused" do
    gone = publish
    kept = publish(OTHER_UID, OTHER_MP3)

    with_forgery_protection do
      get mine_published_pieces_path, headers: FETCHED
      token = response.parsed_body.fetch("token")

      delete published_piece_path(OTHER_UID), headers: FETCHED
      assert_response :unprocessable_entity
      assert_equal({ "error" => "This page is out of date. Reload it and try again." }, response.parsed_body)

      delete published_piece_path(UID), headers: FETCHED.merge("X-CSRF-Token" => token)
      assert_response :ok
      assert_equal [ OTHER_UID ], listed_uids

      get mine_published_pieces_path, headers: FETCHED
      assert_equal [ { "slug" => kept.slug, "uid" => OTHER_UID } ], response.parsed_body["pieces"]
    end

    assert_equal [ kept ], PublishedPiece.all.to_a
    assert_not File.exist?(gone.path)
  end

  test "a thirty-first announcement within a minute is turned away in a sentence" do
    with_announcements_counted do
      30.times do
        post published_pieces_path, params: form
        assert_response :success
      end

      post published_pieces_path, params: form
      assert_response :too_many_requests
      assert_equal({ "error" => TOO_MANY }, response.parsed_body)
    end
  end

  private
    # What the page sends to announce a piece. A page from before there were two kinds names
    # none, and neither does this unless a test gives one.
    def form(bytes = MP3, **values)
      { uid: UID, title: "Low tide", description: "Two sounds.\nRecorded at dusk.", tags: [ "ambient", "tape loop" ],
        byte_size: bytes.bytesize, duration: 361.2, wave: [ 0, 40, 100, 12 ], **values }
    end

    # A slice put where audio goes: an audio piece's file, the audio beside a playable piece,
    # or a playable piece's own file where it was announced with no audio.
    def put_slice(uid, offset, bytes)
      put audio_published_piece_path(uid, offset: offset), params: bytes, headers: OCTETS
    end

    # A slice put where a playable piece's own file goes.
    def put_piece(uid, offset, bytes)
      put piece_published_piece_path(uid, offset: offset), params: bytes, headers: OCTETS
    end

    # A piece anyone can hear, or with `kind: "playable"` and a piece's bytes play, announced
    # and sent whole as the page does it.
    def publish(uid = UID, bytes = MP3, **values)
      post published_pieces_path, params: form(bytes, uid: uid, **values)
      put_slice uid, 0, bytes
      assert_equal "published", response.parsed_body["status"]

      answered_piece
    end

    # A playable piece with audio beside it, announced and sent whole as the page does it:
    # the piece's own file at its address, and its audio where audio goes.
    def publish_with_audio(uid = UID, **values)
      post published_pieces_path, params: form(AMBIENT, uid: uid, kind: "playable", audio_byte_size: MP3.bytesize, **values)
      put_piece uid, 0, AMBIENT
      assert_equal "receiving", response.parsed_body["status"]
      put_slice uid, 0, MP3
      assert_equal "published", response.parsed_body["status"]

      answered_piece
    end

    # The piece the last answer is about, by the address the answer gives it. Whose it is
    # would have to be read from Current, which is a request's to keep and not a test's.
    def answered_piece
      PublishedPiece.find_by!(slug: response.parsed_body.fetch("address").split("/").last)
    end

    # A row as a finished publish leaves it, without its audio: the limits count rows. One
    # given a size for audio beside it is a row with all of that counted too.
    def published_row(byte_size: 2_000, **values)
      @user.published_pieces.new(form(uid: "a-published-row-#{@made = @made.to_i + 1}", byte_size: byte_size, **values)).tap do |piece|
        piece.assign_attributes(bytes_received: byte_size, audio_bytes_received: piece.audio_byte_size.to_i, published_at: Time.current)
        piece.save!(validate: false)
      end
    end

    # The disk's free space as a test says it, for one block.
    def with_free_bytes(bytes)
      held = PublishedPiece.method(:free_bytes)
      PublishedPiece.define_singleton_method(:free_bytes) { bytes }
      yield
    ensure
      PublishedPiece.define_singleton_method(:free_bytes, held)
    end

    def listed_uids
      response.parsed_body["pieces"].pluck("uid")
    end

    # A picture as the form carries it.
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end

    def jpeg(bytes = JPEG)
      Rack::Test::UploadedFile.new(StringIO.new(bytes), "image/jpeg", original_filename: "cover.jpg")
    end

    # As with the disk full: the row is written, and the covers' bytes that follow it are not.
    def while_the_disk_takes_no_picture
      disk = ActiveStorage::Blob.service
      disk.define_singleton_method(:upload) { |*, **| raise Errno::ENOSPC }
      yield
    ensure
      disk.singleton_class.send(:remove_method, :upload)
    end

    # As production is set: the test environment turns the check for forged requests off.
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end

    # The tests keep nothing in the cache, so no announcement would be counted: here they are.
    def with_announcements_counted
      counting = ActiveSupport::Cache::MemoryStore.new
      held = PublishedPiecesController.cache_store
      held.define_singleton_method(:increment) { |*arguments, **options| counting.increment(*arguments, **options) }
      yield
    ensure
      held.singleton_class.send(:remove_method, :increment)
    end
end
