require "test_helper"

class PublicPiecesControllerTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  # The first four bytes are the ones the page's own encoder writes (app/frontend/audio/mp3.ts).
  # The rest are no valid text in any encoding, so a body that was read as text would show.
  MP3 = ("\xFF\xFB\xE0\x64".b + Random.new(41).bytes(49_996)).freeze
  # Pictures by their first bytes: the cover as the panel draws it, and the small one.
  JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(42).bytes(3_000)).freeze
  SMALL_JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(43).bytes(1_000)).freeze
  UID = "2f1c9d0a-7b6e-4c35-9a41-5d8e3b7c6f10".freeze
  # What the process that renders on the server hands back, as the test's stand-in says it.
  RENDERED = %(<div id="app" data-server-rendered="true">rendered on the server</div>)
  # Everything a published piece is to anyone, and nothing more.
  PIECE_KEYS = %w[ slug title by durationSec publishedOn wave tags description path audio cover coverSmall ].freeze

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

  test "a stranger gets the list, a piece's page, its audio and its covers in front of early access, with no cookie" do
    piece = publish_with_covers

    with_early_access do
      addresses(piece).each do |path|
        get path

        assert_response :success, path
        assert_nil response.headers["Set-Cookie"], path
      end

      get public_pieces_path
      assert_equal "public-pieces/index", inertia_props["component"]
    end
  end

  test "nor is any cookie sent where forged requests are refused, as they are in production" do
    piece = publish_with_covers

    with_forgery_protection do
      with_early_access do
        addresses(piece).each do |path|
          get path

          assert_response :success, path
          assert_nil response.headers["Set-Cookie"], path
        end
      end
    end
  end

  test "an owner-only site keeps the code and the sign-in in front of all of it" do
    piece = publish_with_covers

    with_owner_only do
      addresses(piece).each do |path|
        get path
        assert_redirected_to new_session_path, path
      end

      with_early_access do
        addresses(piece).each do |path|
          get path
          assert_redirected_to new_early_access_path, path
        end

        get public_pieces_path(x: 1)
        assert_redirected_to new_early_access_path
      end
    end
  end

  test "a browser too old for the instrument, and what reads a link to preview it, get all of it too" do
    piece = publish_with_covers

    with_early_access do
      TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
        addresses(piece).each do |path|
          get path, headers: { "User-Agent" => user_agent }

          assert_response :success, "#{name} at #{path}"
          assert_nil response.headers["Set-Cookie"], "#{name} at #{path}"
        end
      end
    end
  end

  test "an address written another way is sent to the one way of writing it, and a suffix is no address" do
    piece = publish

    with_early_access do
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

      get "#{public_pieces_path}.json"
      assert_response :not_found

      get "#{public_piece_path(piece.slug)}.mp3"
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
    assert_equal({ "slug" => second.slug, "title" => "High water", "by" => "Robin", "durationSec" => 361.2,
                   "publishedOn" => "7 October 2026", "wave" => [ 0, 40, 100, 12 ], "tags" => [ "ambient", "tape loop" ],
                   "description" => "Two sounds.\nRecorded at dusk.", "path" => public_piece_path(second.slug),
                   "audio" => public_piece_audio_path(second.slug), "cover" => public_piece_cover_path(second.slug),
                   "coverSmall" => public_piece_small_cover_path(second.slug) }, props["pieces"].first)
    assert_equal [ first.slug, "Sam", "5 October 2026", nil, nil ],
                 props["pieces"].last.values_at("slug", "by", "publishedOn", "cover", "coverSmall")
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
    assert_equal PIECE_KEYS.sort, inertia_props["props"]["piece"].keys.sort
    assert_not_includes inertia_props.to_json, "@"
    assert_not_includes inertia_props.to_json, UID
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
    def publish(user = @user, **values)
      announce(user, **values).tap { |piece| piece.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize) }
    end

    def publish_with_covers(**values)
      publish(cover: upload(JPEG), cover_small: upload(SMALL_JPEG), **values)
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

    # Every address anyone may fetch of a piece that has both covers, and the list.
    def addresses(piece)
      [ public_pieces_path, public_piece_path(piece.slug), public_piece_audio_path(piece.slug),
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
