require "test_helper"

class PublicPiecesControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  # The first four bytes are the ones the page's own encoder writes (app/frontend/audio/mp3.ts).
  # The rest are no valid text in any encoding, so a body that was read as text would show.
  MP3 = ("\xFF\xFB\xE0\x64".b + Random.new(41).bytes(49_996)).freeze
  # A piece as Ambient Town saves one is a zip, and begins as a zip does (app/frontend/pages/live/zip.ts).
  AMBIENT = ("PK\x03\x04".b + Random.new(44).bytes(39_996)).freeze
  # Pictures by their first bytes: the cover as the panel draws it, and the small one.
  JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(42).bytes(3_000)).freeze
  SMALL_JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(43).bytes(1_000)).freeze
  UID = "2f1c9d0a-7b6e-4c35-9a41-5d8e3b7c6f10".freeze
  # What the process that renders on the server hands back, as the test's stand-in says it.
  RENDERED = %(<div id="app" data-server-rendered="true">rendered on the server</div>)
  # Everything a published piece is to anyone, and nothing more.
  PIECE_KEYS = %w[ slug kind title by durationSec publishedOn wave tags description path audio file cover coverSmall ].freeze

  # Each test keeps its files in a directory of its own: the workers run side by side.
  setup do
    @user = users(:owner)
    @held_root = PublishedPiece.root
    PublishedPiece.root = @root = Pathname(Dir.mktmpdir("published", Rails.root.join("tmp")))
  end

  teardown do
    FileUtils.rm_rf @root
    PublishedPiece.root = @held_root
  end

  test "where the site asks for no password anyone gets the list, a piece's page, its audio and its covers, with no cookie" do
    piece = publish_with_covers

    addresses(piece).each do |path|
      get path

      assert_response :success, path
      assert_nil response.headers["Set-Cookie"], path
    end
  end

  test "behind early access a stranger gets none of it, not a piece's page, its files or its covers, nor is told which pieces there are" do
    everything = (addresses(publish_with_covers(title: "Low tide")) + addresses(publish_playable_with_covers(users(:other)))).uniq
    assert_equal 9, everything.size

    with_early_access do
      (everything + [ public_piece_path("no-such-piece"), public_pieces_page_path(2) ]).each do |path|
        get path

        assert_redirected_to new_early_access_path, path
        assert_not_includes response.body, "Low tide", path
      end
    end
  end

  test "the password leads a stranger back to the piece they were sent a link to, and to the list" do
    piece = publish_with_covers

    [ [ public_piece_url(piece.slug), "public-pieces/show" ], [ public_pieces_url, "public-pieces/index" ] ].each do |address, page|
      with_early_access do
        get address
        assert_redirected_to new_early_access_path

        post early_access_path, params: { password: "let me in" }
        assert_redirected_to address

        follow_redirect!
        assert_equal page, inertia_props["component"]
      end
      reset!
    end
  end

  test "a browser that has been let in gets the list, a piece's page, its audio and its covers, with no cookie" do
    piece = publish_with_covers

    with_early_access do
      let_in_by_early_access

      addresses(piece).each do |path|
        get path

        assert_response :success, path
        assert_nil response.headers["Set-Cookie"], path
      end

      get public_pieces_path
      assert_equal "public-pieces/index", inertia_props["component"]
    end
  end

  test "a browser that has been let in gets a playable piece's page, its file and its covers the same way, forged requests refused or not" do
    piece = publish_playable_with_covers
    assert_includes addresses(piece), public_piece_file_path(piece.slug)

    with_early_access do
      let_in_by_early_access

      addresses(piece).each do |path|
        get path

        assert_response :success, path
        assert_nil response.headers["Set-Cookie"], path
      end
    end

    with_forgery_protection do
      with_early_access do
        let_in_by_early_access

        addresses(piece).each do |path|
          get path

          assert_response :success, path
          assert_nil response.headers["Set-Cookie"], path
        end
      end
    end
  end

  test "a browser that has been let in gets a playable piece with audio beside it the same way: its page, its audio, its file and its covers" do
    piece = publish_playable_with_audio(cover: upload(JPEG), cover_small: upload(SMALL_JPEG))
    everything = (addresses(piece) + [ public_piece_audio_path(piece.slug) ]).uniq
    assert_equal 6, everything.size

    with_early_access do
      let_in_by_early_access

      everything.each do |path|
        get path

        assert_response :success, path
        assert_nil response.headers["Set-Cookie"], path
      end
    end

    with_forgery_protection do
      with_early_access do
        let_in_by_early_access

        everything.each do |path|
          get path

          assert_response :success, path
          assert_nil response.headers["Set-Cookie"], path
        end
      end
    end

    with_owner_only do
      everything.each do |path|
        get path
        assert_redirected_to new_session_path, path
      end
    end
  end

  test "nor is any cookie sent where forged requests are refused, as they are in production" do
    piece = publish_with_covers

    with_forgery_protection do
      addresses(piece).each do |path|
        get path

        assert_response :success, path
        assert_nil response.headers["Set-Cookie"], path
      end

      with_early_access do
        let_in_by_early_access

        addresses(piece).each do |path|
          get path

          assert_response :success, path
          assert_nil response.headers["Set-Cookie"], path
        end
      end
    end
  end

  test "an owner-only site keeps the code and the sign-in in front of all of it" do
    everything = (addresses(publish_with_covers) + addresses(publish_playable_with_covers(users(:other)))).uniq
    assert_equal 9, everything.size

    with_owner_only do
      everything.each do |path|
        get path
        assert_redirected_to new_session_path, path
      end

      with_early_access do
        everything.each do |path|
          get path
          assert_redirected_to new_early_access_path, path
        end

        get public_pieces_path(x: 1)
        assert_redirected_to new_early_access_path
      end
    end
  end

  test "a browser too old for the instrument gets all of it too, and so does what reads a link to preview it where no password is asked for" do
    everything = (addresses(publish_with_covers) + addresses(publish_playable_with_covers(users(:other)))).uniq

    TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
      everything.each do |path|
        get path, headers: { "User-Agent" => user_agent }

        assert_response :success, "#{name} at #{path}"
        assert_nil response.headers["Set-Cookie"], "#{name} at #{path}"
      end
    end

    with_early_access do
      let_in_by_early_access

      TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
        everything.each do |path|
          get path, headers: { "User-Agent" => user_agent }

          assert_response :success, "#{name} at #{path}"
          assert_nil response.headers["Set-Cookie"], "#{name} at #{path}"
        end
      end
    end
  end

  test "an address written another way is sent to the one way of writing it, and a suffix is no address" do
    piece = publish
    playable = publish_playable(users(:other))

    with_early_access do
      let_in_by_early_access

      get public_pieces_path(x: 1)
      assert_redirected_to public_pieces_path
      assert_nil response.headers["Set-Cookie"]

      get "#{public_pieces_path}/"
      assert_redirected_to public_pieces_path

      get public_pieces_path, env: { "PATH_INFO" => "/#{public_pieces_path}" }
      assert_redirected_to public_pieces_path

      get public_pieces_page_path(2, x: 1)
      assert_redirected_to public_pieces_page_path(2)

      get public_piece_path(piece.slug, from: "somewhere")
      assert_redirected_to public_piece_path(piece.slug)

      get "#{public_piece_audio_path(piece.slug)}/"
      assert_redirected_to public_piece_audio_path(piece.slug)

      get public_piece_cover_path(piece.slug, size: "large")
      assert_redirected_to public_piece_cover_path(piece.slug)

      get public_piece_file_path(playable.slug, download: 1)
      assert_redirected_to public_piece_file_path(playable.slug)
      assert_nil response.headers["Set-Cookie"]

      get "#{public_piece_file_path(playable.slug)}/"
      assert_redirected_to public_piece_file_path(playable.slug)

      get public_piece_file_path(playable.slug), env: { "PATH_INFO" => "/#{public_piece_file_path(playable.slug)}" }
      assert_redirected_to public_piece_file_path(playable.slug)

      get "#{public_pieces_path}.json"
      assert_response :not_found

      get "#{public_piece_path(piece.slug)}.mp3"
      assert_response :not_found

      get "#{public_piece_path(playable.slug)}.ambient"
      assert_response :not_found

      get "#{public_piece_file_path(playable.slug)}.ambient"
      assert_response :not_found
    end
  end

  test "the list holds what is published, newest first, and nothing that is still arriving" do
    travel_to Time.utc(2026, 10, 5, 12)
    first = publish(title: "Low tide")
    travel_to Time.utc(2026, 10, 7, 1, 2, 3)
    second = publish(users(:other), title: "High water", cover: upload(JPEG), cover_small: upload(SMALL_JPEG))
    announce(title: "Half sent")

    get public_pieces_path

    assert_response :success
    assert_equal "public-pieces/index", inertia_props["component"]
    props = inertia_props["props"]
    assert_equal [ 1, false, false ], props.values_at("page", "older", "newer")
    assert_equal [ "High water", "Low tide" ], props["pieces"].pluck("title")
    assert_equal({ "slug" => second.slug, "kind" => "audio", "title" => "High water", "by" => "Robin", "durationSec" => 361.2,
                   "publishedOn" => "7 October 2026", "wave" => [ 0, 40, 100, 12 ], "tags" => [ "ambient", "tape loop" ],
                   "description" => "Two sounds.\nRecorded at dusk.", "path" => public_piece_path(second.slug),
                   "audio" => public_piece_audio_path(second.slug), "file" => nil, "cover" => public_piece_cover_path(second.slug),
                   "coverSmall" => public_piece_small_cover_path(second.slug) }, props["pieces"].first)
    assert_equal [ first.slug, "Sam", "5 October 2026", nil, nil ],
                 props["pieces"].last.values_at("slug", "by", "publishedOn", "cover", "coverSmall")
  end

  test "the list holds pieces of both kinds, each with where its own file is, and is given no script to play one with" do
    travel_to Time.utc(2026, 10, 5, 12)
    audio = publish(title: "Low tide")
    travel_to Time.utc(2026, 10, 8, 17)
    playable = publish_playable(users(:other), title: "High water", cover: upload(JPEG), cover_small: upload(SMALL_JPEG))
    announce(title: "Half sent", kind: "playable", byte_size: AMBIENT.bytesize)

    get public_pieces_path

    assert_response :success
    props = inertia_props["props"]
    # Inertia puts `errors` beside what a page is given, here as everywhere.
    assert_equal %w[ errors newer older page pieces title ], props.keys.sort
    assert_equal [ [ "High water", "playable" ], [ "Low tide", "audio" ] ], props["pieces"].map { |piece| piece.values_at("title", "kind") }
    assert_equal({ "slug" => playable.slug, "kind" => "playable", "title" => "High water", "by" => "Robin", "durationSec" => 32.0,
                   "publishedOn" => "8 October 2026", "wave" => [], "tags" => [ "ambient", "tape loop" ],
                   "description" => "Two sounds.\nRecorded at dusk.", "path" => public_piece_path(playable.slug),
                   "audio" => nil, "file" => public_piece_file_path(playable.slug), "cover" => public_piece_cover_path(playable.slug),
                   "coverSmall" => public_piece_small_cover_path(playable.slug) }, props["pieces"].first)
    assert_equal [ public_piece_audio_path(audio.slug), nil ], props["pieces"].last.values_at("audio", "file")
    assert_equal "/square/#{playable.slug}/piece", public_piece_file_path(playable.slug)
  end

  test "the list says of a playable piece with audio beside it where both are, and of one with none where its file is" do
    travel_to Time.utc(2026, 10, 5, 12)
    alone = publish_playable(title: "Low tide")
    travel_to Time.utc(2026, 10, 8, 21)
    both = publish_playable_with_audio(users(:other), title: "High water", cover: upload(JPEG), cover_small: upload(SMALL_JPEG))

    get public_pieces_path

    assert_response :success
    props = inertia_props["props"]
    assert_equal %w[ errors newer older page pieces title ], props.keys.sort
    assert_equal [ [ "High water", "playable" ], [ "Low tide", "playable" ] ], props["pieces"].map { |piece| piece.values_at("title", "kind") }
    assert_equal({ "slug" => both.slug, "kind" => "playable", "title" => "High water", "by" => "Robin", "durationSec" => 361.2,
                   "publishedOn" => "8 October 2026", "wave" => [ 0, 40, 100, 12 ], "tags" => [ "ambient", "tape loop" ],
                   "description" => "Two sounds.\nRecorded at dusk.", "path" => public_piece_path(both.slug),
                   "audio" => public_piece_audio_path(both.slug), "file" => public_piece_file_path(both.slug),
                   "cover" => public_piece_cover_path(both.slug), "coverSmall" => public_piece_small_cover_path(both.slug) },
                 props["pieces"].first)
    assert_equal [ nil, public_piece_file_path(alone.slug) ], props["pieces"].last.values_at("audio", "file")
    assert_equal [ "/square/#{both.slug}/audio", "/square/#{both.slug}/piece" ],
                 [ public_piece_audio_path(both.slug), public_piece_file_path(both.slug) ]
  end

  test "a piece of two files with one of them whole is not on the list, whichever it is, and is there with the last byte of the other" do
    arriving = announce_playable_with_audio(title: "Half sent")
    arriving.receive(StringIO.new(AMBIENT), offset: 0, length: AMBIENT.bytesize)
    other_way = announce_playable_with_audio(users(:other), title: "Half sent too")
    other_way.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize, beside: true)

    get public_pieces_path

    assert_response :success
    assert_empty inertia_props["props"]["pieces"]

    arriving.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize, beside: true)
    get public_pieces_path
    assert_equal [ "Half sent" ], inertia_props["props"]["pieces"].pluck("title")

    other_way.receive(StringIO.new(AMBIENT), offset: 0, length: AMBIENT.bytesize)
    get public_pieces_path
    assert_equal [ "Half sent too", "Half sent" ], inertia_props["props"]["pieces"].pluck("title")
  end

  test "a page holds 24 pieces, the older ones are on the pages after it, and a page past the end is not there" do
    25.times { |n| published_row(title: "Piece #{n + 1}") }

    get public_pieces_path
    props = inertia_props["props"]
    assert_equal 25.downto(2).map { |n| "Piece #{n}" }, props["pieces"].pluck("title")
    assert_equal [ 1, true, false ], props.values_at("page", "older", "newer")

    get public_pieces_page_path(2)
    assert_response :success
    props = inertia_props["props"]
    assert_equal [ "Piece 1" ], props["pieces"].pluck("title")
    assert_equal [ 2, false, true ], props.values_at("page", "older", "newer")

    get public_pieces_page_path(3)
    assert_response :not_found

    get public_pieces_page_path(1)
    assert_redirected_to public_pieces_path
  end

  test "a list that fills its last page to the end has no older page" do
    24.times { |n| published_row(title: "Piece #{n + 1}") }

    get public_pieces_path
    assert_equal [ 24, false ], [ inertia_props["props"]["pieces"].size, inertia_props["props"]["older"] ]

    get public_pieces_page_path(2)
    assert_response :not_found
  end

  test "with nothing published the list is there, and empty" do
    get public_pieces_path

    assert_response :success
    assert_equal "public-pieces/index", inertia_props["component"]
    assert_equal [ [], 1, false, false ], inertia_props["props"].values_at("pieces", "page", "older", "newer")
  end

  test "nothing a public page is given holds an email address, a piece's uid or a row's number" do
    piece = publish_with_covers(uid: UID)

    get public_pieces_path
    assert_equal PIECE_KEYS.sort, inertia_props["props"]["pieces"].sole.keys.sort
    assert_not_includes inertia_props.to_json, "@"
    assert_not_includes inertia_props.to_json, UID

    get public_piece_path(piece.slug)
    assert_equal %w[ errors piece title ], inertia_props["props"].keys.sort
    assert_equal PIECE_KEYS.sort, inertia_props["props"]["piece"].keys.sort
    assert_not_includes inertia_props.to_json, "@"
    assert_not_includes inertia_props.to_json, UID
  end

  test "nor does anything a playable piece's page is given, which has the same of the piece and the script's address beside it" do
    piece = publish_playable_with_covers(uid: UID)

    get public_pieces_path
    assert_equal PIECE_KEYS.sort, inertia_props["props"]["pieces"].sole.keys.sort
    assert_not_includes inertia_props.to_json, "@"
    assert_not_includes inertia_props.to_json, UID

    get public_piece_path(piece.slug)
    assert_equal %w[ engine errors piece title ], inertia_props["props"].keys.sort
    assert_equal PIECE_KEYS.sort, inertia_props["props"]["piece"].keys.sort
    assert_not_includes inertia_props.to_json, "@"
    assert_not_includes inertia_props.to_json, UID
    assert_not_includes inertia_props.to_json, ".ambient"
  end

  test "nor does anything the page of a playable piece with audio beside it is given, which is no more than any piece's" do
    piece = publish_playable_with_audio(uid: UID, cover: upload(JPEG), cover_small: upload(SMALL_JPEG))

    get public_pieces_path
    assert_equal PIECE_KEYS.sort, inertia_props["props"]["pieces"].sole.keys.sort
    assert_not_includes inertia_props.to_json, "@"
    assert_not_includes inertia_props.to_json, UID

    get public_piece_path(piece.slug)
    assert_equal %w[ engine errors piece title ], inertia_props["props"].keys.sort
    assert_equal PIECE_KEYS.sort, inertia_props["props"]["piece"].keys.sort
    assert_not_includes inertia_props.to_json, "@"
    assert_not_includes inertia_props.to_json, UID
    assert_not_includes inertia_props.to_json, ".ambient"
    assert_not_includes inertia_props.to_json, ".mp3"
  end

  test "the list's head says what it is without waiting for a script" do
    get public_pieces_path

    title = "#{PublicPiecesController::TITLE}: pieces made in Ambient Town"
    assert_equal title, inertia_props["props"]["title"]
    assert_select "html[lang=en][data-lm-theme=graphite]"
    assert_select "title", title
    assert_select "meta[name=description][content=?]", PublicPiecesController::DESCRIPTION
    assert_select "link[rel=canonical][href=?]", public_pieces_url
    assert_select "meta[property='og:title'][content=?]", title
    assert_select "meta[property='og:description'][content=?]", PublicPiecesController::DESCRIPTION
    assert_select "meta[property='og:url'][content=?]", public_pieces_url
    assert_select "meta[property='og:image'][content=?]", "http://www.example.com/welcome.jpg"
    assert_select "meta[property='og:site_name'][content=?]", "Ambient Town"
  end

  test "an older page of the list has a title and an address of its own" do
    25.times { published_row }

    get public_pieces_page_path(2)

    title = "#{PublicPiecesController::TITLE}: pieces made in Ambient Town, page 2"
    assert_equal title, inertia_props["props"]["title"]
    assert_select "title", title
    assert_select "link[rel=canonical][href=?]", public_pieces_page_url(2)
    assert_select "meta[property='og:url'][content=?]", public_pieces_page_url(2)
  end

  test "both stylesheets are written into the page, the landing page's first, and the script is the place's own" do
    get public_pieces_path

    assert_select "style" do |styles|
      assert_equal [ built("welcome.css"), built("public-pieces.css") ], styles.map(&:text)
    end
    assert_select "style", /--lm-bg: ?#232826/
    assert_select "link[rel=stylesheet]", count: 0
    assert_select "link[rel=preload][as=font][crossorigin=anonymous]" do |links|
      assert_match %r{\A/vite-test/assets/jost-latin-wght-normal-.+\.woff2\z}, links.sole["href"]
    end
    assert_select "script[type=module]" do |scripts|
      assert_equal [ ViteRuby.instance.manifest.path_for("public-pieces.tsx") ], scripts.map { |script| script["src"] }
    end
  end

  test "a piece's page says its title, its maker and its cover in the head, for a link's preview" do
    piece = publish_with_covers(title: "Low tide")

    get public_piece_path(piece.slug)

    assert_response :success
    assert_equal "public-pieces/show", inertia_props["component"]
    props = inertia_props["props"]
    assert_equal [ piece.slug, "Low tide", "Sam", public_piece_path(piece.slug), public_piece_audio_path(piece.slug),
                   public_piece_cover_path(piece.slug), public_piece_small_cover_path(piece.slug) ],
                 props["piece"].values_at("slug", "title", "by", "path", "audio", "cover", "coverSmall")

    title = "Low tide by Sam · #{PublicPiecesController::TITLE}"
    assert_equal title, props["title"]
    assert_select "title", title
    assert_select "meta[property='og:title'][content=?]", title
    assert_equal "Two sounds.\nRecorded at dusk.", css_select("meta[name=description]").sole["content"]
    assert_equal "Two sounds.\nRecorded at dusk.", css_select("meta[property='og:description']").sole["content"]
    assert_select "link[rel=canonical][href=?]", public_piece_url(piece.slug)
    assert_select "meta[property='og:url'][content=?]", public_piece_url(piece.slug)
    assert_select "meta[property='og:image'][content=?]", "http://www.example.com#{public_piece_cover_path(piece.slug)}"
    # The cover is the page's own drawing, and the server has not measured it.
    assert_select "meta[property='og:image:width']", count: 0
  end

  test "a playable piece's page is given where its file is and where the script that plays it is, and an audio piece's neither" do
    playable = publish_playable_with_covers(title: "High water")
    audio = publish(users(:other))

    get public_piece_path(playable.slug)

    assert_response :success
    assert_equal "public-pieces/show", inertia_props["component"]
    props = inertia_props["props"]
    assert_equal [ playable.slug, "playable", "High water", "Sam", 32.0, [], public_piece_path(playable.slug), nil,
                   public_piece_file_path(playable.slug), public_piece_cover_path(playable.slug),
                   public_piece_small_cover_path(playable.slug) ],
                 props["piece"].values_at("slug", "kind", "title", "by", "durationSec", "wave", "path", "audio", "file", "cover", "coverSmall")
    # The script as the build named it, which is a file the site serves.
    assert_equal ViteRuby.instance.manifest.path_for("playable.ts"), props["engine"]
    assert_match %r{\A/vite-test/assets/playable-[\w-]+\.js\z}, props["engine"]
    assert Rails.public_path.join(props["engine"].delete_prefix("/")).file?
    # The page reads the script by what it exports. A build that took an entry's exports for
    # unused would leave the file empty (vite.config.ts).
    assert_match(/export\s*\{[^}]*\bas openStage\b/, Rails.public_path.join(props["engine"].delete_prefix("/")).read)

    title = "High water by Sam · #{PublicPiecesController::TITLE}"
    assert_equal title, props["title"]
    assert_select "title", title
    assert_select "link[rel=canonical][href=?]", public_piece_url(playable.slug)
    assert_select "meta[property='og:image'][content=?]", "http://www.example.com#{public_piece_cover_path(playable.slug)}"
    # The page asks for the script when it plays the piece: nothing in the head names it.
    assert_select "script[type=module]" do |scripts|
      assert_equal [ ViteRuby.instance.manifest.path_for("public-pieces.tsx") ], scripts.map { |script| script["src"] }
    end
    assert_select "link[href*=playable]", count: 0

    get public_piece_path(audio.slug)

    assert_response :success
    props = inertia_props["props"]
    assert_not props.key?("engine")
    assert_equal [ "audio", public_piece_audio_path(audio.slug), nil ], props["piece"].values_at("kind", "audio", "file")
  end

  test "the page of a playable piece with audio beside it is given where its audio is, where its file is and where the script is" do
    piece = publish_playable_with_audio(title: "High water", cover: upload(JPEG), cover_small: upload(SMALL_JPEG))

    get public_piece_path(piece.slug)

    assert_response :success
    assert_equal "public-pieces/show", inertia_props["component"]
    props = inertia_props["props"]
    assert_equal [ piece.slug, "playable", "High water", "Sam", 361.2, [ 0, 40, 100, 12 ], public_piece_path(piece.slug),
                   public_piece_audio_path(piece.slug), public_piece_file_path(piece.slug), public_piece_cover_path(piece.slug),
                   public_piece_small_cover_path(piece.slug) ],
                 props["piece"].values_at("slug", "kind", "title", "by", "durationSec", "wave", "path", "audio", "file", "cover", "coverSmall")
    # The script as the build named it, as any playable piece's page is given it.
    assert_equal ViteRuby.instance.manifest.path_for("playable.ts"), props["engine"]
    assert Rails.public_path.join(props["engine"].delete_prefix("/")).file?

    title = "High water by Sam · #{PublicPiecesController::TITLE}"
    assert_equal title, props["title"]
    assert_select "title", title
    assert_select "link[rel=canonical][href=?]", public_piece_url(piece.slug)
    assert_select "meta[property='og:image'][content=?]", "http://www.example.com#{public_piece_cover_path(piece.slug)}"
    assert_select "script[type=module]" do |scripts|
      assert_equal [ ViteRuby.instance.manifest.path_for("public-pieces.tsx") ], scripts.map { |script| script["src"] }
    end
    assert_select "link[href*=playable]", count: 0

    # Both of the addresses the page is given lead to what they say.
    get props["piece"]["audio"]
    assert_response :success
    assert_equal [ "audio/mpeg", MP3 ], [ response.media_type, response.body.b ]

    get props["piece"]["file"]
    assert_response :success
    assert_equal [ "application/zip", AMBIENT ], [ response.media_type, response.body.b ]
  end

  test "a playable piece with audio beside it and no words of its own is described as a playable piece" do
    piece = publish_playable_with_audio(description: "")

    get public_piece_path(piece.slug)

    assert_select "meta[name=description][content=?]", "A playable piece by Sam, made in Ambient Town."
    assert_select "meta[property='og:description'][content=?]", "A playable piece by Sam, made in Ambient Town."
  end

  test "a playable piece with no words of its own is described as one, with its maker's name where there is one" do
    piece = publish_playable(description: "")

    get public_piece_path(piece.slug)

    assert_select "meta[name=description][content=?]", "A playable piece by Sam, made in Ambient Town."
    assert_select "meta[property='og:description'][content=?]", "A playable piece by Sam, made in Ambient Town."

    @user.update_columns(name: nil)
    get public_piece_path(piece.slug)

    assert_select "title", "Low tide · #{PublicPiecesController::TITLE}"
    assert_select "meta[name=description][content=?]", "A playable piece made in Ambient Town."

    described = publish_playable(users(:other))
    get public_piece_path(described.slug)

    assert_equal "Two sounds.\nRecorded at dusk.", css_select("meta[name=description]").sole["content"]
  end

  test "a piece with no words of its own is described by a sentence that names its maker" do
    piece = publish(description: "")

    get public_piece_path(piece.slug)

    assert_select "meta[name=description][content=?]", "A piece by Sam, made in Ambient Town."
    assert_select "meta[property='og:description'][content=?]", "A piece by Sam, made in Ambient Town."
  end

  test "a piece whose account has no name any more is shown without one" do
    piece = publish(description: "")
    @user.update_columns(name: nil)

    get public_piece_path(piece.slug)

    assert_response :success
    assert_nil inertia_props["props"]["piece"]["by"]
    assert_select "title", "Low tide · #{PublicPiecesController::TITLE}"
    assert_select "meta[name=description][content=?]", "A piece made in Ambient Town."
  end

  test "a piece with no cover has its page, the landing page's picture for a preview, and no cover to fetch" do
    piece = publish

    get public_piece_path(piece.slug)
    assert_response :success
    assert_equal [ nil, nil ], inertia_props["props"]["piece"].values_at("cover", "coverSmall")
    assert_select "meta[property='og:image'][content=?]", "http://www.example.com/welcome.jpg"
    assert_select "meta[property='og:image:width'][content=?]", "1200"

    get public_piece_cover_path(piece.slug)
    assert_response :not_found

    get public_piece_small_cover_path(piece.slug)
    assert_response :not_found
  end

  test "a title and a name with markup in them are written into the head as the text they are" do
    title = %(</title><script>alert("a title")</script>)
    @user.update!(name: %("><script>alert(1)</script>))
    piece = publish(title: title)

    get public_piece_path(piece.slug)

    assert_response :success
    assert_not_includes response.body, "<script>alert"
    whole = %(#{title} by "><script>alert(1)</script> · #{PublicPiecesController::TITLE})
    assert_select "title", whole
    assert_select "meta[property='og:title'][content=?]", whole
    assert_equal title, inertia_props["props"]["piece"]["title"]

    get public_pieces_path
    assert_not_includes response.body, "<script>alert"
  end

  test "the pages are rendered on the server" do
    piece = publish

    asked = rendering do
      get public_pieces_path
      assert_includes response.body, RENDERED

      get public_piece_path(piece.slug)
      assert_includes response.body, RENDERED
    end

    assert_equal %w[ public-pieces/index public-pieces/show ], asked.pluck("component")
    assert_equal [ public_pieces_path, public_piece_path(piece.slug) ], asked.pluck("url")
    assert_equal piece.slug, asked.last["props"]["piece"]["slug"]
  end

  test "a playable piece's page is rendered on the server too, from what the page is given" do
    piece = publish_playable

    asked = rendering do
      get public_piece_path(piece.slug)
      assert_includes response.body, RENDERED
    end

    assert_equal [ "public-pieces/show" ], asked.pluck("component")
    assert_equal [ "playable", public_piece_file_path(piece.slug) ], asked.sole["props"]["piece"].values_at("kind", "file")
    assert_equal ViteRuby.instance.manifest.path_for("playable.ts"), asked.sole["props"]["engine"]
  end

  test "the page of a playable piece with audio beside it is rendered on the server from both of its addresses" do
    piece = publish_playable_with_audio

    asked = rendering do
      get public_piece_path(piece.slug)
      assert_includes response.body, RENDERED
    end

    assert_equal [ "public-pieces/show" ], asked.pluck("component")
    assert_equal [ "playable", public_piece_audio_path(piece.slug), public_piece_file_path(piece.slug) ],
                 asked.sole["props"]["piece"].values_at("kind", "audio", "file")
    assert_equal ViteRuby.instance.manifest.path_for("playable.ts"), asked.sole["props"]["engine"]
  end

  test "a rendering is kept for a day and handed out again, and a new piece is a new rendering at once" do
    keeping_renderings do
      rendering do |asked|
        2.times { get public_pieces_path }
        assert_includes response.body, RENDERED
        assert_equal 1, asked.size

        publish
        get public_pieces_path
        assert_equal 2, asked.size

        travel 23.hours
        get public_pieces_path
        assert_includes response.body, RENDERED
        assert_equal 2, asked.size

        travel 2.hours
        get public_pieces_path
        assert_equal 3, asked.size
      end
    end
  end

  test "a playable piece's file is sent as the zip it is, to save under the piece's address, and with no cookie" do
    piece = publish_playable

    get public_piece_file_path(piece.slug)

    assert_response :success
    assert_equal AMBIENT, response.body.b
    assert_equal "application/zip", response.media_type
    assert_equal AMBIENT.bytesize.to_s, response.headers["Content-Length"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_match(/\Aattachment; filename="#{piece.slug}\.ambient"/, response.headers["Content-Disposition"])
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_no_match(/public/, response.headers["Cache-Control"].to_s)
    assert_nil response.headers["Set-Cookie"]
  end

  test "asked for a part of a playable piece's file, the app sends that part, and says so of a part past its end" do
    piece = publish_playable

    get public_piece_file_path(piece.slug), headers: { "Range" => "bytes=100-199" }

    assert_response :partial_content
    assert_equal AMBIENT[100, 100], response.body.b
    assert_equal "bytes 100-199/#{AMBIENT.bytesize}", response.headers["Content-Range"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_equal "100", response.headers["Content-Length"]
    assert_equal "application/zip", response.media_type
    assert_match(/\Aattachment; filename="#{piece.slug}\.ambient"/, response.headers["Content-Disposition"])
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_no_match(/public/, response.headers["Cache-Control"].to_s)

    get public_piece_file_path(piece.slug), headers: { "Range" => "bytes=39900-" }
    assert_response :partial_content
    assert_equal AMBIENT[39_900..], response.body.b

    get public_piece_file_path(piece.slug), headers: { "Range" => "bytes=#{AMBIENT.bytesize}-" }
    assert_response :range_not_satisfiable
    assert_equal "bytes */#{AMBIENT.bytesize}", response.headers["Content-Range"]
  end

  test "behind the server that stands in front, that server is handed a playable piece's file as it is handed audio" do
    piece = publish_playable

    get public_piece_file_path(piece.slug), headers: { "X-Sendfile-Type" => "X-Sendfile", "Range" => "bytes=100-199" }

    assert_response :ok
    assert_equal piece.path.to_s, response.headers["X-Sendfile"]
    assert_equal ".ambient", piece.path.extname
    assert_equal "identity", response.headers["Content-Encoding"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_empty response.body
    assert_nil response.headers["Content-Range"]
    assert_equal "application/zip", response.media_type
    assert_match(/\Aattachment; filename="#{piece.slug}\.ambient"/, response.headers["Content-Disposition"])
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_no_match(/public/, response.headers["Cache-Control"].to_s)
  end

  test "the audio beside a playable piece is sent as an audio piece's is: the MP3 it is, to play in the page, and with no cookie" do
    piece = publish_playable_with_audio

    get public_piece_audio_path(piece.slug)

    assert_response :success
    assert_equal MP3, response.body.b
    assert_equal "audio/mpeg", response.media_type
    assert_equal MP3.bytesize.to_s, response.headers["Content-Length"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_match(/\Ainline; filename="#{piece.slug}\.mp3"/, response.headers["Content-Disposition"])
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_no_match(/public/, response.headers["Cache-Control"].to_s)
    assert_nil response.headers["Set-Cookie"]
  end

  test "asked for a part of the audio beside a playable piece, the app sends that part, and says so of a part past its end" do
    piece = publish_playable_with_audio

    get public_piece_audio_path(piece.slug), headers: { "Range" => "bytes=100-199" }

    assert_response :partial_content
    assert_equal MP3[100, 100], response.body.b
    assert_equal "bytes 100-199/#{MP3.bytesize}", response.headers["Content-Range"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_equal "100", response.headers["Content-Length"]
    assert_equal "audio/mpeg", response.media_type
    assert_match(/\Ainline; filename="#{piece.slug}\.mp3"/, response.headers["Content-Disposition"])
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_no_match(/public/, response.headers["Cache-Control"].to_s)

    get public_piece_audio_path(piece.slug), headers: { "Range" => "bytes=49900-" }
    assert_response :partial_content
    assert_equal MP3[49_900..], response.body.b

    get public_piece_audio_path(piece.slug), headers: { "Range" => "bytes=#{MP3.bytesize}-" }
    assert_response :range_not_satisfiable
    assert_equal "bytes */#{MP3.bytesize}", response.headers["Content-Range"]
  end

  test "a playable piece with audio beside it still sends its own file as the zip it is, to save, and any part of it" do
    piece = publish_playable_with_audio

    get public_piece_file_path(piece.slug)

    assert_response :success
    assert_equal AMBIENT, response.body.b
    assert_equal "application/zip", response.media_type
    assert_equal AMBIENT.bytesize.to_s, response.headers["Content-Length"]
    assert_match(/\Aattachment; filename="#{piece.slug}\.ambient"/, response.headers["Content-Disposition"])
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_no_match(/public/, response.headers["Cache-Control"].to_s)
    assert_nil response.headers["Set-Cookie"]

    get public_piece_file_path(piece.slug), headers: { "Range" => "bytes=100-199" }
    assert_response :partial_content
    assert_equal AMBIENT[100, 100], response.body.b
    assert_equal "application/zip", response.media_type
  end

  test "behind the server that stands in front, that server is handed each of the two files at its own address" do
    piece = publish_playable_with_audio
    sent = { public_piece_audio_path(piece.slug) => [ piece.audio_path, "audio/mpeg", /\Ainline; filename="#{piece.slug}\.mp3"/ ],
             public_piece_file_path(piece.slug) => [ piece.path, "application/zip", /\Aattachment; filename="#{piece.slug}\.ambient"/ ] }

    sent.each do |path, (file, type, disposition)|
      get path, headers: { "X-Sendfile-Type" => "X-Sendfile", "Range" => "bytes=100-199" }

      assert_response :ok, path
      assert_equal file.to_s, response.headers["X-Sendfile"], path
      assert_equal "identity", response.headers["Content-Encoding"], path
      assert_equal "bytes", response.headers["Accept-Ranges"], path
      assert_empty response.body, path
      assert_nil response.headers["Content-Range"], path
      assert_equal type, response.media_type, path
      assert_match disposition, response.headers["Content-Disposition"], path
      assert_equal "nosniff", response.headers["X-Content-Type-Options"], path
      assert_no_match(/public/, response.headers["Cache-Control"].to_s, path)
    end

    assert_equal [ ".mp3", ".ambient" ], [ piece.audio_path.extname, piece.path.extname ]
  end

  test "a piece of two files with only one of them whole is not there: not its page, its audio or its file, though the bytes are on the disk" do
    file_whole = announce_playable_with_audio
    file_whole.receive(StringIO.new(AMBIENT), offset: 0, length: AMBIENT.bytesize)
    file_whole.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000, beside: true)
    audio_whole = announce_playable_with_audio(users(:other))
    audio_whole.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize, beside: true)
    audio_whole.receive(StringIO.new(AMBIENT[0, 15_000]), offset: 0, length: 15_000)

    [ file_whole, audio_whole ].each do |piece|
      assert_not piece.published?
      assert File.file?(piece.path)
      assert File.file?(piece.audio_path)

      [ public_piece_path(piece.slug), public_piece_audio_path(piece.slug), public_piece_file_path(piece.slug) ].each do |path|
        [ {}, { "Range" => "bytes=100-199" }, { "X-Sendfile-Type" => "X-Sendfile" } ].each do |headers|
          get path, headers: headers

          assert_response :not_found, "#{path} #{headers}"
          assert_nil response.headers["X-Sendfile"], "#{path} #{headers}"
          assert_not_includes response.body.b, AMBIENT[0, 100]
          assert_not_includes response.body.b, MP3[0, 100]
        end
      end
    end

    # The last byte of the other file, and all of it is there.
    file_whole.receive(StringIO.new(MP3[20_000..]), offset: 20_000, length: 30_000, beside: true)
    audio_whole.receive(StringIO.new(AMBIENT[15_000..]), offset: 15_000, length: 25_000)

    [ file_whole, audio_whole ].each do |piece|
      [ public_piece_path(piece.slug), public_piece_audio_path(piece.slug), public_piece_file_path(piece.slug) ].each do |path|
        get path
        assert_response :success, path
      end
    end
  end

  test "a playable piece with audio beside it that was taken down is not there: not its page, its audio, its file or its covers" do
    piece = publish_playable_with_audio(cover: upload(JPEG), cover_small: upload(SMALL_JPEG))
    there = addresses(piece) + [ public_piece_audio_path(piece.slug) ] - [ public_pieces_path ]
    assert_equal 5, there.size

    there.each do |path|
      get path
      assert_response :success, path
    end

    perform_enqueued_jobs { piece.destroy! }

    there.each do |path|
      get path
      assert_response :not_found, path
    end

    get public_piece_audio_path(piece.slug), headers: { "Range" => "bytes=100-199" }
    assert_response :not_found
    assert_not File.exist?(piece.path)
    assert_not File.exist?(piece.audio_path)

    get public_pieces_path
    assert_empty inertia_props["props"]["pieces"]
  end

  test "a playable piece whose audio is gone from the disk has none to send, and its file and its page are still there" do
    piece = publish_playable_with_audio
    File.delete piece.audio_path

    [ {}, { "Range" => "bytes=100-199" }, { "X-Sendfile-Type" => "X-Sendfile" } ].each do |headers|
      get public_piece_audio_path(piece.slug), headers: headers

      assert_response :not_found, headers.to_s
      assert_nil response.headers["X-Sendfile"], headers.to_s
      # The piece's own file is never sent in its audio's place.
      assert_not_includes response.body.b, AMBIENT[0, 100]
    end

    get public_piece_file_path(piece.slug)
    assert_response :success
    assert_equal AMBIENT, response.body.b

    get public_piece_path(piece.slug)
    assert_response :success
  end

  test "a playable piece has no audio to fetch and an audio piece no file, whichever way either is asked for" do
    playable, audio = publish_playable, publish(users(:other))

    [ public_piece_audio_path(playable.slug), public_piece_file_path(audio.slug) ].each do |path|
      [ {}, { "Range" => "bytes=100-199" }, { "X-Sendfile-Type" => "X-Sendfile" } ].each do |headers|
        get path, headers: headers

        assert_response :not_found, "#{path} #{headers}"
        assert_nil response.headers["X-Sendfile"], "#{path} #{headers}"
        assert_not_includes response.body.b, AMBIENT[0, 100]
        assert_not_includes response.body.b, MP3[0, 100]
      end
    end
  end

  test "an unknown piece and one that is still arriving have no file to fetch, though the bytes are on the disk" do
    arriving = announce(kind: "playable", byte_size: AMBIENT.bytesize)
    arriving.receive(StringIO.new(AMBIENT[0, 15_000]), offset: 0, length: 15_000)
    assert File.file?(arriving.path)

    [ public_piece_file_path("no-such-piece"), public_piece_file_path(arriving.slug), public_piece_path(arriving.slug) ].each do |path|
      get path
      assert_response :not_found, path

      get path, headers: { "X-Sendfile-Type" => "X-Sendfile" }
      assert_response :not_found, path
      assert_nil response.headers["X-Sendfile"], path
    end
  end

  test "a playable piece that was taken down is not there: not its page, its file or its covers" do
    piece = publish_playable_with_covers
    there = addresses(piece) - [ public_pieces_path ]

    there.each do |path|
      get path
      assert_response :success, path
    end

    perform_enqueued_jobs { piece.destroy! }

    there.each do |path|
      get path
      assert_response :not_found, path
    end

    get public_piece_file_path(piece.slug), headers: { "Range" => "bytes=100-199" }
    assert_response :not_found
    assert_not File.exist?(piece.path)

    get public_pieces_path
    assert_empty inertia_props["props"]["pieces"]
  end

  test "a published playable piece whose file is gone from the disk has none to send, and its page is still there" do
    piece = publish_playable
    File.delete piece.path

    [ {}, { "Range" => "bytes=100-199" }, { "X-Sendfile-Type" => "X-Sendfile" } ].each do |headers|
      get public_piece_file_path(piece.slug), headers: headers

      assert_response :not_found, headers.to_s
      assert_nil response.headers["X-Sendfile"], headers.to_s
    end

    get public_piece_path(piece.slug)
    assert_response :success
  end

  test "a piece that is unknown or still arriving, and a page past the end, are not there, and nothing is rendered for them" do
    arriving = announce(cover: upload(JPEG), cover_small: upload(SMALL_JPEG))
    arriving.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)
    assert File.file?(arriving.path)

    asked = rendering do
      [ public_piece_path("no-such-piece"), public_piece_path(arriving.slug), public_pieces_page_path(2) ].each do |path|
        get path

        assert_response :not_found, path
        assert_select "script[data-page]", { count: 0 }, path
        assert_not_includes response.body, RENDERED
      end
    end

    assert_empty asked
  end

  test "a published piece's audio is sent to play in the page, as the kind of file the server says it is" do
    piece = publish

    get public_piece_audio_path(piece.slug)

    assert_response :success
    assert_equal MP3, response.body.b
    assert_equal "audio/mpeg", response.media_type
    assert_equal MP3.bytesize.to_s, response.headers["Content-Length"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_match(/\Ainline; filename="#{piece.slug}\.mp3"/, response.headers["Content-Disposition"])
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_no_match(/public/, response.headers["Cache-Control"].to_s)
    assert_nil response.headers["Set-Cookie"]
  end

  test "asked for a part of it where no server stands in front, the app sends that part, so that seeking works" do
    piece = publish

    get public_piece_audio_path(piece.slug), headers: { "Range" => "bytes=100-199" }

    assert_response :partial_content
    assert_equal MP3[100, 100], response.body.b
    assert_equal "bytes 100-199/#{MP3.bytesize}", response.headers["Content-Range"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_equal "100", response.headers["Content-Length"]
    assert_equal "audio/mpeg", response.media_type
    assert_match(/\Ainline; filename="#{piece.slug}\.mp3"/, response.headers["Content-Disposition"])
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_no_match(/public/, response.headers["Cache-Control"].to_s)

    get public_piece_audio_path(piece.slug), headers: { "Range" => "bytes=49900-" }
    assert_response :partial_content
    assert_equal MP3[49_900..], response.body.b
  end

  test "a part that is past the end of the file is answered as that, with how long the file is" do
    piece = publish

    get public_piece_audio_path(piece.slug), headers: { "Range" => "bytes=#{MP3.bytesize}-" }

    assert_response :range_not_satisfiable
    assert_equal "bytes */#{MP3.bytesize}", response.headers["Content-Range"]
  end

  test "behind the server that stands in front in production, that server is handed the file, and the parts are its to send" do
    piece = publish

    get public_piece_audio_path(piece.slug), headers: { "X-Sendfile-Type" => "X-Sendfile", "Range" => "bytes=100-199" }

    assert_response :ok
    assert_equal piece.path.to_s, response.headers["X-Sendfile"]
    assert_equal "identity", response.headers["Content-Encoding"]
    assert_equal "bytes", response.headers["Accept-Ranges"]
    assert_empty response.body
    assert_nil response.headers["Content-Range"]
    assert_equal "audio/mpeg", response.media_type
    assert_match(/\Ainline; filename="#{piece.slug}\.mp3"/, response.headers["Content-Disposition"])
    assert_equal "nosniff", response.headers["X-Content-Type-Options"]
    assert_no_match(/public/, response.headers["Cache-Control"].to_s)
  end

  test "its covers are sent as JPEGs to show in the page, the same ways" do
    piece = publish_with_covers

    { public_piece_cover_path(piece.slug) => JPEG, public_piece_small_cover_path(piece.slug) => SMALL_JPEG }.each do |path, bytes|
      get path

      assert_response :success, path
      assert_equal bytes, response.body.b, path
      assert_equal "image/jpeg", response.media_type, path
      assert_match(/\Ainline; filename="#{piece.slug}\.jpg"/, response.headers["Content-Disposition"], path)
      assert_equal "nosniff", response.headers["X-Content-Type-Options"], path
      assert_no_match(/public/, response.headers["Cache-Control"].to_s, path)

      get path, headers: { "Range" => "bytes=0-9" }
      assert_response :partial_content, path
      assert_equal bytes[0, 10], response.body.b, path
      assert_equal "image/jpeg", response.media_type, path
    end

    get public_piece_cover_path(piece.slug), headers: { "X-Sendfile-Type" => "X-Sendfile" }
    assert_response :success
    assert_equal ActiveStorage::Blob.service.path_for(piece.cover.key), response.headers["X-Sendfile"]
    assert_equal "image/jpeg", response.media_type
    assert_empty response.body
  end

  test "a piece that was taken down is not there: not its page, its audio or its covers" do
    piece = publish_with_covers
    there = addresses(piece) - [ public_pieces_path ]

    there.each do |path|
      get path
      assert_response :success, path
    end

    perform_enqueued_jobs { piece.destroy! }

    there.each do |path|
      get path
      assert_response :not_found, path
    end

    get public_piece_audio_path(piece.slug), headers: { "Range" => "bytes=100-199" }
    assert_response :not_found

    get public_pieces_path
    assert_empty inertia_props["props"]["pieces"]
  end

  test "a piece that is still arriving has no audio and no covers to fetch, though its files are on the disk" do
    piece = announce(cover: upload(JPEG), cover_small: upload(SMALL_JPEG))
    piece.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)
    assert File.file?(piece.path)
    assert File.file?(ActiveStorage::Blob.service.path_for(piece.cover.key))

    [ public_piece_audio_path(piece.slug), public_piece_cover_path(piece.slug), public_piece_small_cover_path(piece.slug) ].each do |path|
      get path
      assert_response :not_found, path

      get path, headers: { "X-Sendfile-Type" => "X-Sendfile" }
      assert_response :not_found, path
      assert_nil response.headers["X-Sendfile"], path
    end
  end

  test "a published piece whose file is gone from the disk has no audio to send" do
    piece = publish
    File.delete piece.path

    get public_piece_audio_path(piece.slug)
    assert_response :not_found

    get public_piece_audio_path(piece.slug), headers: { "Range" => "bytes=100-199" }
    assert_response :not_found

    get public_piece_audio_path(piece.slug), headers: { "X-Sendfile-Type" => "X-Sendfile" }
    assert_response :not_found
    assert_nil response.headers["X-Sendfile"]

    get public_piece_path(piece.slug)
    assert_response :success
  end

  private
    # What the page sends to announce a piece. Each is a piece of its own.
    def form(**values)
      { uid: "a-piece-number-#{@made = @made.to_i + 1}", title: "Low tide", description: "Two sounds.\nRecorded at dusk.",
        tags: [ "ambient", "tape loop" ], byte_size: MP3.bytesize, duration: 361.2, wave: [ 0, 40, 100, 12 ], **values }
    end

    # A piece that was announced and has none of its audio yet.
    def announce(user = @user, **values)
      PublishedPiece.announce(user, form(**values)).tap do |piece|
        raise piece.errors.full_messages.to_sentence unless piece.persisted?
      end
    end

    # A piece anyone can hear: announced and sent whole.
    def publish(user = @user, bytes: MP3, **values)
      announce(user, byte_size: bytes.bytesize, **values).tap { |piece| piece.receive(StringIO.new(bytes), offset: 0, length: bytes.bytesize) }
    end

    def publish_with_covers(**values)
      publish(cover: upload(JPEG), cover_small: upload(SMALL_JPEG), **values)
    end

    # A piece anyone can play live: announced as the piece itself, with the length of its loop
    # and no wave, as the page sends one, and sent whole.
    def publish_playable(user = @user, **values)
      publish(user, bytes: AMBIENT, kind: "playable", duration: 32, wave: [], **values)
    end

    def publish_playable_with_covers(user = @user, **values)
      publish_playable(user, cover: upload(JPEG), cover_small: upload(SMALL_JPEG), **values)
    end

    # A playable piece announced with audio beside it, as long as that audio plays and with
    # its wave, and none of either file yet.
    def announce_playable_with_audio(user = @user, **values)
      announce(user, kind: "playable", byte_size: AMBIENT.bytesize, audio_byte_size: MP3.bytesize, **values)
    end

    # A piece anyone can play live or hear: announced with audio beside it, and both files
    # sent whole.
    def publish_playable_with_audio(user = @user, **values)
      announce_playable_with_audio(user, **values).tap do |piece|
        piece.receive(StringIO.new(AMBIENT), offset: 0, length: AMBIENT.bytesize)
        piece.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize, beside: true)
      end
    end

    # A row as a finished publish leaves it, without its audio: an account holds 20 pieces
    # at most, and a page of the list holds more.
    def published_row(**values)
      @user.published_pieces.new(form(**values)).tap do |piece|
        piece.assign_attributes(bytes_received: piece.byte_size, published_at: Time.current)
        piece.save!(validate: false)
      end
    end

    # A picture as a form carries it.
    def upload(bytes)
      Rack::Test::UploadedFile.new(StringIO.new(bytes), "image/jpeg", original_filename: "cover.jpg")
    end

    # Every address anyone may fetch of a piece that has both covers, and the list. A piece has
    # its audio or its own file, by its kind. A playable piece with audio beside it has its
    # audio as well, which a test of one adds.
    def addresses(piece)
      [ public_pieces_path, public_piece_path(piece.slug),
        piece.playable? ? public_piece_file_path(piece.slug) : public_piece_audio_path(piece.slug),
        public_piece_cover_path(piece.slug), public_piece_small_cover_path(piece.slug) ]
    end

    # A stylesheet as the build wrote it.
    def built(stylesheet)
      Rails.public_path.join(ViteRuby.instance.manifest.path_for(stylesheet).delete_prefix("/")).read
    end

    # Stands in for the Node process: answers each page it is asked to render with RENDERED,
    # and returns the pages it was asked for, which the block is handed too (WelcomesControllerTest).
    def rendering
      asked = []
      server = TCPServer.new("127.0.0.1", 0)
      answering = Thread.new do
        loop do
          client = server.accept
          head = client.readpartial(65_536)
          head << client.readpartial(65_536) until head.include?("\r\n\r\n")
          header, body = head.split("\r\n\r\n", 2)
          length = header[/content-length: (\d+)/i, 1].to_i
          body << client.readpartial(65_536) while body.bytesize < length
          asked << JSON.parse(body)
          answer = { head: [], body: RENDERED }.to_json
          client.write "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: #{answer.bytesize}\r\nConnection: close\r\n\r\n#{answer}"
          client.close
        end
      rescue IOError
        # Closed below: nothing more is asked.
      end

      with_renderer_at("http://127.0.0.1:#{server.addr[1]}") { yield asked }
      asked
    ensure
      server&.close
      answering&.join(1)
    end

    # As production is set: a bundle is there to run, and its process is asked at this address.
    # A controller keeps the settings it was first asked with, so they are changed where it
    # keeps them, and whatever renders pages on this machine is left out of the test.
    def with_renderer_at(url)
      kept = PublicPiecesController._inertia_configuration
      PublicPiecesController.instance_variable_set :@_inertia_configuration,
        kept.merge(InertiaRails::Configuration.new(ssr_url: url, ssr_bundle: nil))
      yield
    ensure
      PublicPiecesController.instance_variable_set :@_inertia_configuration, kept
    end

    # As production is set: there is a cache to keep a rendering in. The test environment has none.
    def keeping_renderings
      held, Rails.cache = Rails.cache, ActiveSupport::Cache::MemoryStore.new
      yield
    ensure
      Rails.cache = held
    end

    # As production is set: the test environment turns the check for forged requests off.
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
