require "test_helper"

class IsolationHeadersTest < ActionDispatch::IntegrationTest
  test "authenticated page responses carry cross-origin isolation headers" do
    sign_in_as(users(:owner))

    get root_path

    assert_equal "same-origin", response.headers["Cross-Origin-Opener-Policy"]
    assert_equal "credentialless", response.headers["Cross-Origin-Embedder-Policy"]
  end

  test "login page response carries cross-origin isolation headers" do
    get new_session_path

    assert_equal "same-origin", response.headers["Cross-Origin-Opener-Policy"]
    assert_equal "credentialless", response.headers["Cross-Origin-Embedder-Policy"]
  end

  # A worker's script is refused by an isolated page unless it carries the policy
  # itself, and in production the bundle is served from public/.
  test "what public/ serves carries them too, beside its cache header" do
    get "/icon.svg"

    assert_response :success
    assert_equal "same-origin", response.headers["Cross-Origin-Opener-Policy"]
    assert_equal "credentialless", response.headers["Cross-Origin-Embedder-Policy"]
    assert_match "max-age", response.headers["Cache-Control"]
  end

  # The public place's pages and the radio's are pages of their own, not the instrument's, and a piece's
  # audio leaves by the app or by the server in front of it. All of them are answers of the app's.
  test "the public place's page, the radio's and a piece's audio carry them too, whichever way the audio is sent" do
    held = PublishedPiece.root
    PublishedPiece.root = root = Pathname(Dir.mktmpdir("published", Rails.root.join("tmp")))
    audio = "\xFF\xFB\xE0\x64".b + Random.new(51).bytes(1_996)
    piece = PublishedPiece.announce(users(:owner), uid: "a-piece-to-hear", title: "Low tide", byte_size: audio.bytesize, duration: 12)
    piece.receive(StringIO.new(audio), offset: 0, length: audio.bytesize)

    asked = [ [ public_pieces_path, {} ], [ public_piece_path(piece.slug), {} ], [ public_piece_audio_path(piece.slug), {} ],
              [ public_piece_audio_path(piece.slug), { "Range" => "bytes=0-99" } ],
              [ public_piece_audio_path(piece.slug), { "X-Sendfile-Type" => "X-Sendfile" } ],
              [ radio_path, {} ], [ radio_pieces_path, {} ] ]

    asked.each do |path, headers|
      get path, headers: headers

      assert_includes [ 200, 206 ], response.status, "#{path} #{headers}"
      assert_equal "same-origin", response.headers["Cross-Origin-Opener-Policy"], "#{path} #{headers}"
      assert_equal "credentialless", response.headers["Cross-Origin-Embedder-Policy"], "#{path} #{headers}"
    end
  ensure
    FileUtils.rm_rf root if root
    PublishedPiece.root = held if held
  end

  # A playable piece is played by the instrument's engine, which needs the page it runs on to
  # be isolated as the instrument's own page is, and reads the piece's file from there.
  test "a playable piece's page and its file carry them too, whichever way the file is sent" do
    held = PublishedPiece.root
    PublishedPiece.root = root = Pathname(Dir.mktmpdir("published", Rails.root.join("tmp")))
    file = "PK\x03\x04".b + Random.new(52).bytes(1_996)
    piece = PublishedPiece.announce(users(:owner), uid: "a-piece-to-play", kind: "playable", title: "Low tide", byte_size: file.bytesize, duration: 12)
    piece.receive(StringIO.new(file), offset: 0, length: file.bytesize)

    asked = [ [ public_piece_path(piece.slug), {} ], [ public_piece_file_path(piece.slug), {} ],
              [ public_piece_file_path(piece.slug), { "Range" => "bytes=0-99" } ],
              [ public_piece_file_path(piece.slug), { "X-Sendfile-Type" => "X-Sendfile" } ] ]

    asked.each do |path, headers|
      get path, headers: headers

      assert_includes [ 200, 206 ], response.status, "#{path} #{headers}"
      assert_equal "same-origin", response.headers["Cross-Origin-Opener-Policy"], "#{path} #{headers}"
      assert_equal "credentialless", response.headers["Cross-Origin-Embedder-Policy"], "#{path} #{headers}"
    end
  ensure
    FileUtils.rm_rf root if root
    PublishedPiece.root = held if held
  end
end
