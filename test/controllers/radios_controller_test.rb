require "test_helper"

class RadiosControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  # The first four bytes are the ones the page's own encoder writes (app/frontend/audio/mp3.ts).
  MP3 = ("\xFF\xFB\xE0\x64".b + Random.new(61).bytes(49_996)).freeze
  # A piece as Ambient Town saves one is a zip, and begins as a zip does (app/frontend/pages/live/zip.ts).
  AMBIENT = ("PK\x03\x04".b + Random.new(64).bytes(39_996)).freeze
  # Pictures by their first bytes: the cover as the panel draws it, and the small one.
  JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(62).bytes(3_000)).freeze
  SMALL_JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(63).bytes(1_000)).freeze
  UID = "7c2e4b9a-1d5f-4a83-b6c0-9e3f8a1d2b47".freeze
  # A row's number that no other number in an answer could be taken for.
  ROW = 987_654_321
  # What the process that renders on the server hands back, as the test's stand-in says it.
  RENDERED = %(<div id="app" data-server-rendered="true">rendered on the server</div>)
  # Everything the radio is told of a piece it plays the audio of, and nothing more.
  PIECE_KEYS = %w[ slug title by durationSec path audio cover coverSmall ].freeze
  # And of a piece it plays live: where the piece itself is, beside the rest.
  PLAYABLE_KEYS = (PIECE_KEYS + %w[ file ]).freeze

  # Each test keeps its audio in a directory of its own: the workers run side by side.
  setup do
    @user = users(:owner)
    @held_root = PublishedPiece.root
    PublishedPiece.root = @root = Pathname(Dir.mktmpdir("published", Rails.root.join("tmp")))
  end

  teardown do
    FileUtils.rm_rf @root
    PublishedPiece.root = @held_root
  end

  test "where the site asks for no password anyone gets the page and its list, with no cookie" do
    publish_with_covers
    assert_equal [ "/radio", "/radio/pieces" ], addresses

    addresses.each do |path|
      get path

      assert_response :success, path
      assert_nil response.headers["Set-Cookie"], path
    end
  end

  test "behind early access a stranger gets neither the page nor its list, and the password leads back to the page" do
    publish_with_covers

    with_early_access do
      addresses.each do |path|
        get path
        assert_redirected_to new_early_access_path, path
      end

      # The page asks for its list as a fetch does, which is told in words.
      get radio_pieces_path, headers: { "Accept" => "application/json" }
      assert_response :forbidden
      assert_equal({ "error" => EarlyAccessGate::LOCKED }, response.parsed_body)

      get radio_path
      post early_access_path, params: { password: "let me in" }
      assert_redirected_to radio_url

      follow_redirect!
      assert_equal "radio/show", inertia_props["component"]
    end
  end

  test "a browser that has been let in gets the page and its list, with no cookie" do
    publish_with_covers

    with_early_access do
      let_in_by_early_access

      addresses.each do |path|
        get path

        assert_response :success, path
        assert_nil response.headers["Set-Cookie"], path
      end

      get radio_path
      assert_equal "radio/show", inertia_props["component"]

      # The page asks for its list as a fetch does, and is not told to give the password.
      get radio_pieces_path, headers: { "Accept" => "application/json" }
      assert_response :success
      assert_equal 1, response.parsed_body["pieces"].size
      assert_nil response.headers["Set-Cookie"]
    end
  end

  test "nor is any cookie sent where forged requests are refused, as they are in production" do
    publish_with_covers

    with_forgery_protection do
      addresses.each do |path|
        get path

        assert_response :success, path
        assert_nil response.headers["Set-Cookie"], path
      end

      with_early_access do
        let_in_by_early_access

        addresses.each do |path|
          get path

          assert_response :success, path
          assert_nil response.headers["Set-Cookie"], path
        end
      end
    end
  end

  test "an owner-only site keeps the code and the sign-in in front of the page and its list" do
    publish_with_covers

    with_owner_only do
      addresses.each do |path|
        get path
        assert_redirected_to new_session_path, path
      end

      with_early_access do
        addresses.each do |path|
          get path
          assert_redirected_to new_early_access_path, path
        end

        get radio_path(x: 1)
        assert_redirected_to new_early_access_path

        get radio_pieces_path, headers: { "Accept" => "application/json" }
        assert_response :forbidden
        assert_equal({ "error" => EarlyAccessGate::LOCKED }, JSON.parse(response.body))
      end
    end
  end

  test "a browser too old for the instrument gets both too, and so does what reads a link to preview it where no password is asked for" do
    publish_with_covers

    TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
      addresses.each do |path|
        get path, headers: { "User-Agent" => user_agent }

        assert_response :success, "#{name} at #{path}"
        assert_nil response.headers["Set-Cookie"], "#{name} at #{path}"
      end
    end

    with_early_access do
      let_in_by_early_access

      TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
        addresses.each do |path|
          get path, headers: { "User-Agent" => user_agent }

          assert_response :success, "#{name} at #{path}"
          assert_nil response.headers["Set-Cookie"], "#{name} at #{path}"
        end
      end
    end
  end

  test "an address written another way is sent to the one way of writing it, and a suffix is no address" do
    publish

    with_early_access do
      let_in_by_early_access

      get radio_path(x: 1)
      assert_redirected_to radio_path
      assert_nil response.headers["Set-Cookie"]

      get "#{radio_path}/"
      assert_redirected_to radio_path

      get radio_path, env: { "PATH_INFO" => "/#{radio_path}" }
      assert_redirected_to radio_path

      get radio_pieces_path(since: "yesterday")
      assert_redirected_to radio_pieces_path

      get "#{radio_pieces_path}/"
      assert_redirected_to radio_pieces_path

      get "#{radio_path}.json"
      assert_response :not_found

      get "#{radio_pieces_path}.json"
      assert_response :not_found
    end
  end

  test "the page is given its name, its list, and where the list, the public place and the front door are" do
    publish

    get radio_path

    assert_response :success
    assert_equal "radio/show", inertia_props["component"]
    props = inertia_props["props"]
    assert_equal %w[ engine home list pieces playable square title ], props.keys.sort - %w[ errors ]
    assert_equal [ RadiosController::TITLE, radio_pieces_path, public_pieces_path, root_path ],
                 props.values_at("title", "list", "square", "home")
    assert_equal [ 1, 0 ], props.values_at("pieces", "playable").map(&:size)
  end

  test "the page is told where the script that plays a playable piece is, as the build named it, whatever is published" do
    get radio_path

    engine = inertia_props["props"]["engine"]
    assert_equal ViteRuby.instance.manifest.path_for(PublicPiecesController::ENGINE), engine
    assert_match %r{\A/vite-test/assets/playable-[\w-]+\.js\z}, engine
    assert Rails.public_path.join(engine.delete_prefix("/")).file?

    # The page's own script does not carry it: it is asked for by this address, once a piece is to be played live.
    assert_select "script[type=module]" do |scripts|
      assert_equal [ ViteRuby.instance.manifest.path_for("radio.tsx") ], scripts.map { |script| script["src"] }
    end
    assert_select "link[rel=modulepreload][href=?]", engine, count: 0
  end

  test "the list holds what is published, newest first: of each its name, its maker, its length and where it is" do
    travel_to Time.utc(2026, 10, 5, 12)
    first = publish(title: "Low tide")
    travel_to Time.utc(2026, 10, 7, 1, 2, 3)
    second = publish(users(:other), title: "High water", cover: upload(JPEG), cover_small: upload(SMALL_JPEG))

    get radio_path

    pieces = inertia_props["props"]["pieces"]
    assert_equal [ "High water", "Low tide" ], pieces.pluck("title")
    assert_equal({ "slug" => second.slug, "title" => "High water", "by" => "Robin", "durationSec" => 361.2,
                   "path" => public_piece_path(second.slug), "audio" => public_piece_audio_path(second.slug),
                   "cover" => public_piece_cover_path(second.slug), "coverSmall" => public_piece_small_cover_path(second.slug) },
                 pieces.first)
    assert_equal({ "slug" => first.slug, "title" => "Low tide", "by" => "Sam", "durationSec" => 361.2,
                   "path" => public_piece_path(first.slug), "audio" => public_piece_audio_path(first.slug),
                   "cover" => nil, "coverSmall" => nil },
                 pieces.last)
  end

  test "a piece whose account has no name any more is on the list without one" do
    publish
    @user.update_columns(name: nil)

    get radio_pieces_path

    assert_response :success
    assert_equal [ [ "Low tide", nil ] ], listed.map { |piece| piece.values_at("title", "by") }
  end

  test "only what is published is on the list: not a piece that is still arriving, nor one that was taken down" do
    kept = publish(title: "Low tide")
    taken_down = publish(users(:other), title: "High water", cover: upload(JPEG), cover_small: upload(SMALL_JPEG))
    arriving = announce(title: "Half sent")
    arriving.receive(StringIO.new(MP3[0, 20_000]), offset: 0, length: 20_000)
    assert File.file?(arriving.path)

    get radio_path
    assert_equal [ taken_down.slug, kept.slug ], inertia_props["props"]["pieces"].pluck("slug")

    get radio_pieces_path
    assert_equal [ taken_down.slug, kept.slug ], listed.pluck("slug")

    perform_enqueued_jobs { taken_down.destroy! }

    get radio_path
    assert_equal [ kept.slug ], inertia_props["props"]["pieces"].pluck("slug")

    get radio_pieces_path
    assert_equal [ kept.slug ], listed.pluck("slug")
  end

  test "a playable piece with no audio beside it is on a list of its own, with where the piece itself is and no audio: the page plays it live" do
    travel_to Time.utc(2026, 10, 5, 12)
    heard = publish(title: "Low tide")
    travel_to Time.utc(2026, 10, 8, 21)
    played = publish_playable(users(:other), title: "Tide table", duration: 32, cover: upload(JPEG), cover_small: upload(SMALL_JPEG))
    assert_equal [ true, false ], [ played.playable?, played.audio? ]

    get radio_path

    props = inertia_props["props"]
    assert_equal [ heard.slug ], props["pieces"].pluck("slug")
    assert_equal [ { "slug" => played.slug, "title" => "Tide table", "by" => "Robin", "durationSec" => 32.0,
                     "path" => public_piece_path(played.slug), "audio" => nil, "file" => public_piece_file_path(played.slug),
                     "cover" => public_piece_cover_path(played.slug), "coverSmall" => public_piece_small_cover_path(played.slug) } ],
                 props["playable"]

    get radio_pieces_path
    assert_equal props.values_at("pieces", "playable"), [ listed, played_live ]

    # Where the list says the piece is, there is the file that was published.
    get played_live.sole.fetch("file")
    assert_response :success
    assert_equal [ "application/zip", AMBIENT ], [ response.media_type, response.body.b ]
  end

  test "a page that was open before playable pieces were played here reads `pieces` alone: it holds what it always did" do
    heard = publish(title: "Low tide", cover: upload(JPEG), cover_small: upload(SMALL_JPEG))
    publish_playable(users(:other), title: "Tide table")
    both = publish_playable_with_audio(title: "High water")

    get radio_pieces_path

    assert_equal [ both.slug, heard.slug ], listed.pluck("slug")
    assert_equal [ PIECE_KEYS.sort ], listed.map { |piece| piece.keys.sort }.uniq
    # Such a page gives a deck whatever `audio` says, so each one says where an MP3 is.
    listed.each do |piece|
      get piece.fetch("audio")
      assert_response :success
      assert_equal "audio/mpeg", response.media_type
    end
  end

  test "a playable piece published with audio beside it is on the list with that audio, which is what the radio plays of it" do
    travel_to Time.utc(2026, 10, 5, 12)
    heard = publish(title: "Low tide")
    travel_to Time.utc(2026, 10, 8, 21)
    both = publish_playable_with_audio(users(:other), title: "Tide table", duration: 187.5, cover: upload(JPEG), cover_small: upload(SMALL_JPEG))
    assert_equal [ true, true ], [ both.playable?, both.audio? ]

    get radio_path

    pieces = inertia_props["props"]["pieces"]
    assert_equal [ both.slug, heard.slug ], pieces.pluck("slug")
    assert_equal [], inertia_props["props"]["playable"]
    assert_equal({ "slug" => both.slug, "title" => "Tide table", "by" => "Robin", "durationSec" => 187.5,
                   "path" => public_piece_path(both.slug), "audio" => public_piece_audio_path(both.slug),
                   "cover" => public_piece_cover_path(both.slug), "coverSmall" => public_piece_small_cover_path(both.slug) },
                 pieces.first)

    get radio_pieces_path
    assert_equal pieces, listed

    # Where the list says its audio is, there is the MP3 that was published beside the piece.
    get listed.first.fetch("audio")
    assert_response :success
    assert_equal [ "audio/mpeg", MP3 ], [ response.media_type, response.body.b ]
  end

  test "every piece is on one list or the other, and has one thing to play: its audio, or the piece itself where there is no audio of it" do
    publish(title: "Low tide")
    publish_playable(users(:other), title: "Tide table")
    publish_playable_with_audio(title: "High water")
    publish_playable(title: "Slack water")

    get radio_pieces_path

    assert_equal [ [ "High water", true, false ], [ "Low tide", true, false ] ],
                 listed.map { |piece| [ piece["title"], piece["audio"].present?, piece["file"].present? ] }
    assert_equal [ [ "Slack water", false, true ], [ "Tide table", false, true ] ],
                 played_live.map { |piece| [ piece["title"], piece["audio"].present?, piece["file"].present? ] }
  end

  test "a playable piece is left off the list until its file is whole" do
    arriving = announce(kind: "playable", byte_size: AMBIENT.bytesize, title: "Half sent")
    arriving.receive(StringIO.new(AMBIENT[0, 20_000]), offset: 0, length: 20_000)

    get radio_pieces_path
    assert_equal [ [], [] ], [ listed, played_live ]

    arriving.receive(StringIO.new(AMBIENT[20_000..]), offset: 20_000, length: AMBIENT.bytesize - 20_000)

    get radio_pieces_path
    assert_equal [ [], [ arriving.slug ] ], [ listed, played_live.pluck("slug") ]
  end

  test "a playable piece with audio beside it is left off the list until both of its files are whole, whichever comes last" do
    audio_whole = announce_playable_with_audio(title: "Tide table")
    audio_whole.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize, beside: true)
    file_whole = announce_playable_with_audio(users(:other), title: "High water")
    file_whole.receive(StringIO.new(AMBIENT), offset: 0, length: AMBIENT.bytesize)
    assert File.file?(audio_whole.audio_path)

    get radio_path
    assert_equal [ [], [] ], inertia_props["props"].values_at("pieces", "playable")

    get radio_pieces_path
    assert_equal [ [], [] ], [ listed, played_live ]

    audio_whole.receive(StringIO.new(AMBIENT), offset: 0, length: AMBIENT.bytesize)

    get radio_pieces_path
    assert_equal [ audio_whole.slug ], listed.pluck("slug")

    file_whole.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize, beside: true)

    get radio_pieces_path
    assert_equal [ file_whole.slug, audio_whole.slug ], listed.pluck("slug")

    get radio_path
    assert_equal [ file_whole.slug, audio_whole.slug ], inertia_props["props"]["pieces"].pluck("slug")
  end

  test "a playable piece with audio beside it that was taken down leaves the list" do
    kept = publish(title: "Low tide")
    taken_down = publish_playable_with_audio(users(:other), title: "Tide table")

    get radio_pieces_path
    assert_equal [ taken_down.slug, kept.slug ], listed.pluck("slug")

    perform_enqueued_jobs { taken_down.destroy! }

    get radio_pieces_path
    assert_equal [ kept.slug ], listed.pluck("slug")
  end

  test "the list is told no more of a playable piece with audio beside it than of an audio piece: not its kind, nor its file" do
    both = publish_playable_with_audio(cover: upload(JPEG), cover_small: upload(SMALL_JPEG))

    get radio_pieces_path

    assert_equal PIECE_KEYS.sort, listed.sole.keys.sort
    assert_equal [], played_live
    assert_not_includes response.body, public_piece_file_path(both.slug)
    assert_not_includes listed.to_json, "playable"
  end

  test "a playable piece that was taken down leaves the list" do
    kept = publish(title: "Low tide")
    taken_down = publish_playable(users(:other), title: "Tide table")

    get radio_pieces_path
    assert_equal [ [ kept.slug ], [ taken_down.slug ] ], [ listed, played_live ].map { |list| list.pluck("slug") }

    perform_enqueued_jobs { taken_down.destroy! }

    get radio_pieces_path
    assert_equal [ [ kept.slug ], [] ], [ listed, played_live ].map { |list| list.pluck("slug") }
  end

  test "with playable pieces alone the radio has those to play" do
    played = publish_playable

    get radio_pieces_path

    assert_equal [], listed
    assert_equal [ [ played.slug, nil, public_piece_file_path(played.slug) ] ], played_live.map { |piece| piece.values_at("slug", "audio", "file") }
  end

  test "with nothing published the page is there, and its list is empty" do
    get radio_path

    assert_response :success
    assert_equal "radio/show", inertia_props["component"]
    assert_equal [ [], [] ], inertia_props["props"].values_at("pieces", "playable")

    get radio_pieces_path

    assert_response :success
    assert_equal({ "pieces" => [], "playable" => [] }, JSON.parse(response.body))
  end

  test "the list asked for by itself is the page's own, as JSON" do
    publish_with_covers
    publish(users(:other), title: "High water")
    publish_playable(title: "Tide table")

    get radio_path
    on_the_page = inertia_props["props"].slice("pieces", "playable")
    assert_equal [ 2, 1 ], on_the_page.values.map(&:size)

    get radio_pieces_path

    assert_response :success
    assert_equal "application/json", response.media_type
    assert_equal on_the_page, JSON.parse(response.body)
  end

  test "a piece published while the page plays is on the list the next time it is asked for" do
    publish(title: "Low tide")

    get radio_pieces_path
    assert_equal [ "Low tide" ], listed.pluck("title")

    publish(users(:other), title: "High water")

    get radio_pieces_path
    assert_equal [ "High water", "Low tide" ], listed.pluck("title")
  end

  test "the list holds the newest pieces up to its limit, and the older ones are left off it" do
    assert_equal 500, RadiosController::PIECE_LIMIT
    5.times { |n| published_row(title: "Piece #{n + 1}") }

    stub_const(RadiosController, :PIECE_LIMIT, 3) do
      get radio_path
      assert_equal [ "Piece 5", "Piece 4", "Piece 3" ], inertia_props["props"]["pieces"].pluck("title")

      get radio_pieces_path
      assert_equal [ "Piece 5", "Piece 4", "Piece 3" ], listed.pluck("title")
    end

    get radio_pieces_path
    assert_equal 5.downto(1).map { |n| "Piece #{n}" }, listed.pluck("title")
  end

  test "the limit is on the two lists together: the newest pieces of either kind" do
    published_row(title: "Piece 1")
    published_row(title: "Piece 2", kind: "playable")
    published_row(title: "Piece 3")
    published_row(title: "Piece 4", kind: "playable")

    stub_const(RadiosController, :PIECE_LIMIT, 3) do
      get radio_pieces_path
      assert_equal [ [ "Piece 3" ], [ "Piece 4", "Piece 2" ] ], [ listed, played_live ].map { |list| list.pluck("title") }
    end
  end

  test "nothing the page or its list is given holds an email address, a piece's uid or a row's number" do
    publish_with_covers
    publish_playable(title: "Tide table")
    row = published_row(id: ROW, uid: UID, title: "High water")
    assert_equal [ ROW, UID ], [ row.id, row.uid ]

    get radio_path
    assert_response :success
    assert_equal [ PIECE_KEYS.sort ], inertia_props["props"]["pieces"].map { |piece| piece.keys.sort }.uniq
    assert_equal [ PLAYABLE_KEYS.sort ], inertia_props["props"]["playable"].map { |piece| piece.keys.sort }.uniq
    assert_equal [ 2, 1 ], inertia_props["props"].values_at("pieces", "playable").map(&:size)
    on_the_page = inertia_props.to_json
    whole_page = response.body

    get radio_pieces_path
    assert_response :success
    assert_equal [ PIECE_KEYS.sort ], listed.map { |piece| piece.keys.sort }.uniq
    assert_equal [ PLAYABLE_KEYS.sort ], played_live.map { |piece| piece.keys.sort }.uniq

    # The page's stylesheets have an @ of their own, so the whole page is asked for the
    # address itself and what the page is given for any at all.
    [ on_the_page, response.body ].each { |given| assert_not_includes given, "@" }

    [ on_the_page, whole_page, response.body ].each do |answer|
      [ UID, ROW.to_s, @user.id.to_s, @user.email_address ].each { |held_back| assert_not_includes answer, held_back }
    end
  end

  test "the head says what the radio is without waiting for a script" do
    get radio_path

    assert_equal "Ambient Town Radio", RadiosController::TITLE
    assert_equal RadiosController::TITLE, inertia_props["props"]["title"]
    assert_select "html[lang=en][data-lm-theme=graphite]"
    assert_select "title", RadiosController::TITLE
    assert_select "meta[name=description][content=?]", RadiosController::DESCRIPTION
    assert_select "link[rel=canonical][href=?]", radio_url
    assert_select "meta[property='og:type'][content=?]", "website"
    assert_select "meta[property='og:site_name'][content=?]", "Ambient Town"
    assert_select "meta[property='og:title'][content=?]", RadiosController::TITLE
    assert_select "meta[property='og:description'][content=?]", RadiosController::DESCRIPTION
    assert_select "meta[property='og:url'][content=?]", radio_url
    assert_select "meta[property='og:image'][content=?]", "http://www.example.com/welcome.jpg"
    assert_select "meta[property='og:image:width'][content=?]", "1200"
    assert_select "meta[property='og:image:height'][content=?]", "630"
    assert_select "meta[name='twitter:card'][content=?]", "summary_large_image"
    assert Rails.public_path.join("welcome.jpg").file?
  end

  test "what the head says of the radio is one sentence, and names the public place as that place names itself" do
    assert_includes RadiosController::DESCRIPTION, PublicPiecesController::TITLE
    assert_match(/\A[^.]+\.\z/, RadiosController::DESCRIPTION)
  end

  test "both stylesheets are written into the page, the landing page's first, and the script is the radio's own" do
    get radio_path

    assert_select "style" do |styles|
      assert_equal [ built("welcome.css"), built("radio.css") ], styles.map(&:text)
    end
    assert_select "style", /--lm-bg: ?#232826/
    assert_select "link[rel=stylesheet]", count: 0
    assert_select "link[rel=preload][as=font][crossorigin=anonymous]" do |links|
      assert_match %r{\A/vite-test/assets/jost-latin-wght-normal-.+\.woff2\z}, links.sole["href"]
    end
    assert_select "script[type=module]" do |scripts|
      assert_equal [ ViteRuby.instance.manifest.path_for("radio.tsx") ], scripts.map { |script| script["src"] }
    end
  end

  test "the page is not rendered on the server: where a process renders pages, it is asked for nothing" do
    publish

    asked = rendering do
      get radio_path

      assert_response :success
      assert_not_includes response.body, RENDERED
      assert_select "div#app:not([data-server-rendered])"
      assert_equal "radio/show", inertia_props["component"]
    end

    assert_empty asked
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
    def publish(user = @user, **values)
      announce(user, **values).tap { |piece| piece.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize) }
    end

    def publish_with_covers(**values)
      publish(cover: upload(JPEG), cover_small: upload(SMALL_JPEG), **values)
    end

    # A piece anyone can play live, with no audio beside it: announced and its file sent whole.
    def publish_playable(user = @user, **values)
      announce(user, kind: "playable", byte_size: AMBIENT.bytesize, **values).tap do |piece|
        piece.receive(StringIO.new(AMBIENT), offset: 0, length: AMBIENT.bytesize)
      end
    end

    # A playable piece announced with audio beside it, and none of either file yet.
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

    # A row as a finished publish leaves it, without its audio: the radio reads the rows
    # and never the files, and a row made here can be given a number of the test's choosing.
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

    # The page and its list: every address the radio has.
    def addresses
      [ radio_path, radio_pieces_path ]
    end

    # The pieces of the list that was just asked for which the radio plays the audio of.
    def listed
      JSON.parse(response.body).fetch("pieces")
    end

    # And the ones it plays live.
    def played_live
      JSON.parse(response.body).fetch("playable")
    end

    # A stylesheet as the build wrote it.
    def built(stylesheet)
      Rails.public_path.join(ViteRuby.instance.manifest.path_for(stylesheet).delete_prefix("/")).read
    end

    # Stands in for the Node process: answers each page it is asked to render with RENDERED,
    # and returns the pages it was asked for (PublicPiecesControllerTest).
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

      with_renderer_at("http://127.0.0.1:#{server.addr[1]}") { yield }
      asked
    ensure
      server&.close
      answering&.join(1)
    end

    # As production is set: a bundle is there to run, and its process is asked at this address.
    # A controller keeps the settings it was first asked with, so they are changed where it
    # keeps them. Whether the page is rendered there is left as the controller has it.
    def with_renderer_at(url)
      kept = RadiosController._inertia_configuration
      RadiosController.instance_variable_set :@_inertia_configuration,
        kept.merge(InertiaRails::Configuration.new(ssr_url: url, ssr_bundle: nil))
      yield
    ensure
      RadiosController.instance_variable_set :@_inertia_configuration, kept
    end

    # As production is set: the test environment turns the check for forged requests off.
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
