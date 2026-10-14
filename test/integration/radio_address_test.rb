require "test_helper"

# The radio's own address (RadioAddress): the site's host name with "radio." before it.
# There the radio is the front page, what its page asks for is answered where it stands,
# and every other address is sent to the site's own host. At the site's own host nothing
# is different for it.
class RadioAddressTest < ActionDispatch::IntegrationTest
  # The first four bytes are the ones the page's own encoder writes (app/frontend/audio/mp3.ts).
  MP3 = ("\xFF\xFB\xE0\x64".b + Random.new(71).bytes(49_996)).freeze
  # Pictures by their first bytes: the cover as the panel draws it, and the small one.
  JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(72).bytes(3_000)).freeze
  SMALL_JPEG = ("\xFF\xD8\xFF\xE0".b + Random.new(73).bytes(1_000)).freeze
  # A piece's file by its first bytes: a zip, as the app writes one.
  AMBIENT = ("PK\x03\x04".b + Random.new(74).bytes(19_996)).freeze
  SITE = "ambient.example".freeze
  RADIO = "radio.#{SITE}".freeze

  # Each test keeps its audio in a directory of its own: the workers run side by side.
  setup do
    @held_root = PublishedPiece.root
    PublishedPiece.root = @root = Pathname(Dir.mktmpdir("published", Rails.root.join("tmp")))
    @piece = publish
    host! RADIO
  end

  teardown do
    FileUtils.rm_rf @root
    PublishedPiece.root = @held_root
  end

  test "the radio is the front page there, for anyone, with no cookie, and names that address as its own" do
    get "/"

    assert_response :success
    assert_nil response.headers["Set-Cookie"]
    assert_equal "radio/show", inertia_props["component"]
    assert_select "link[rel=canonical][href=?]", "http://#{RADIO}/"
    assert_select "meta[property='og:url'][content=?]", "http://#{RADIO}/"
  end

  # The password is given at the site's own address, and what a browser keeps of it is kept
  # for that address: at the radio's own no browser has it, one that was let in included.
  test "behind early access the front page there leads to the radio's page at the site, where the password is given and kept" do
    with_early_access do
      host! SITE
      let_in_by_early_access
      host! RADIO

      get "/"
      assert_response :found
      assert_equal "http://#{SITE}/radio", response.location
      assert_nil response.headers["Set-Cookie"]

      follow_redirect!
      assert_equal "radio/show", inertia_props["component"]
    end

    reset!
    host! RADIO

    with_early_access do
      get "/radio"
      assert_redirected_to "http://#{RADIO}/"
      follow_redirect!
      assert_equal "http://#{SITE}/radio", response.location

      follow_redirect!
      assert_equal "http://#{SITE}/early-access/new", response.location

      post "http://#{SITE}/early-access", params: { password: "let me in" }
      assert_equal "http://#{SITE}/radio", response.location

      follow_redirect!
      assert_equal "radio/show", inertia_props["component"]
    end
  end

  test "the page asks for its list, the audio and the covers where it stands, and is sent to the site for the rest" do
    get "/"

    props = inertia_props["props"]
    assert_equal [ "/radio/pieces", "http://#{SITE}/square", "http://#{SITE}/" ], props.values_at("list", "square", "home")
    assert_equal [ {
      "path" => "http://#{SITE}/square/#{@piece.slug}", "audio" => "/square/#{@piece.slug}/audio",
      "cover" => "/square/#{@piece.slug}/cover", "coverSmall" => "/square/#{@piece.slug}/cover-small"
    } ], props["pieces"].map { |piece| piece.slice("path", "audio", "cover", "coverSmall") }
  end

  test "a playable piece is played where the page stands: its file is asked for there, as is the script that plays it" do
    played = publish_playable

    get "/"

    props = inertia_props["props"]
    assert_equal({ "path" => "http://#{SITE}/square/#{played.slug}", "audio" => nil, "file" => "/square/#{played.slug}/piece" },
                 props["playable"].sole.slice("path", "audio", "file"))
    assert_equal ViteRuby.instance.manifest.path_for(PublicPiecesController::ENGINE), props["engine"]
    assert props["engine"].start_with?("/vite-test/assets/")

    get props["playable"].sole["file"]
    assert_response :success
    assert_equal [ "application/zip", AMBIENT ], [ response.media_type, response.body.b ]

    get props["engine"]
    assert_response :success
    assert_equal "text/javascript", response.media_type
  end

  test "its list, the audio and the covers of a piece, and the health check are answered there" do
    get "/radio/pieces", headers: { "Accept" => "application/json" }
    assert_response :success
    assert_equal [ @piece.slug ], response.parsed_body["pieces"].pluck("slug")
    assert_equal "http://#{SITE}/square/#{@piece.slug}", response.parsed_body["pieces"].first["path"]

    get "/square/#{@piece.slug}/audio"
    assert_response :success
    assert_equal MP3, response.body.b

    get "/square/#{@piece.slug}/cover"
    assert_response :success
    assert_equal JPEG, response.body.b

    get "/square/#{@piece.slug}/cover-small"
    assert_response :success
    assert_equal SMALL_JPEG, response.body.b

    played = publish_playable
    get "/square/#{played.slug}/piece"
    assert_response :success
    assert_equal AMBIENT, response.body.b

    # The picture the page's head names for a link's preview.
    get "/welcome.jpg"
    assert_response :success
    assert_equal "image/jpeg", response.media_type

    get "/up"
    assert_response :success
  end

  test "behind early access none of that is answered there but the health check" do
    played = publish_playable

    with_early_access do
      get "/radio/pieces", headers: { "Accept" => "application/json" }
      assert_response :forbidden

      [ "/square/#{@piece.slug}/audio", "/square/#{@piece.slug}/cover", "/square/#{@piece.slug}/cover-small",
        "/square/#{played.slug}/piece" ].each do |address|
        get address
        assert_redirected_to "http://#{RADIO}/early-access/new", address
      end

      get "/up"
      assert_response :success
    end
  end

  test "the page's address at the site is sent to the front page there, and the front page is written one way" do
    get "/radio"
    assert_redirected_to "http://#{RADIO}/"

    get "/?from=a-link"
    assert_redirected_to "http://#{RADIO}/"
  end

  test "every other address is sent to the same address at the site, with what it was asked with" do
    [ "/square", "/square/#{@piece.slug}", "/square/page/2", "/welcome", "/session/new", "/download",
      "/arrangements", "/published", "/radio/pieces/more", "/nothing/at/all.json", "/town?x=1&y=two" ].each do |address|
      get address

      assert_response :found, address
      assert_equal "http://#{SITE}#{address}", response.location, address
      assert_nil response.headers["Set-Cookie"], address
    end
  end

  test "nothing is taken there that the site takes: a sign-in is sent to the site and makes no session" do
    assert_no_difference -> { Session.count } do
      post "/session", params: { email_address: users(:owner).email_address, password: "password" }
    end

    assert_response :found
    assert_equal "http://#{SITE}/session", response.location
    assert_nil response.headers["Set-Cookie"]
  end

  test "an owner-only site keeps the sign-in in front of the radio there too, at the site" do
    with_owner_only do
      get "/"
      assert_redirected_to "http://#{RADIO}/session/new"

      follow_redirect!
      assert_equal "http://#{SITE}/session/new", response.location
    end
  end

  test "the port a request came by is kept on the way to the site" do
    host! "radio.localhost:3000"

    get "/square"
    assert_equal "http://localhost:3000/square", response.location
  end

  test "a host is the radio's only where the rest of its name is one of the site's own" do
    with_hosts SITE, RADIO do
      get "/"
      assert_equal "radio/show", inertia_props["component"]

      get "/square"
      assert_equal "http://#{SITE}/square", response.location
    end

    # A site whose own name begins with "radio." is the whole site, as it was.
    with_hosts RADIO do
      get "/square"
      assert_response :success

      get "/radio"
      assert_response :success
      assert_equal [ "/square", "/" ], inertia_props["props"].values_at("square", "home")
      assert_select "link[rel=canonical][href=?]", "http://#{RADIO}/radio"

      get "/"
      assert_not_equal "radio/show", inertia_props["component"]
    end
  end

  test "at the site's own host nothing is different: the radio is at its path and the front door is the site's" do
    host! SITE

    get "/radio"
    assert_response :success
    assert_equal [ "/radio/pieces", "/square", "/" ], inertia_props["props"].values_at("list", "square", "home")
    assert_equal "/square/#{@piece.slug}", inertia_props["props"]["pieces"].first["path"]
    assert_select "link[rel=canonical][href=?]", "http://#{SITE}/radio"

    get "/"
    assert_response :success
    assert_not_equal "radio/show", inertia_props["component"]

    get "/square"
    assert_response :success

    get "/nothing/at/all"
    assert_response :not_found
  end

  test "a name that only has radio in it is not the radio's" do
    [ "radiometer.example", "my-radio.#{SITE}", "www.radio.#{SITE}" ].each do |name|
      host! name

      get "/square"
      assert_response :success, name
    end
  end

  private
    # A piece anyone can hear, with both covers: announced and sent whole.
    def publish
      form = { uid: "a-piece-on-the-radio", title: "Low tide", description: "Two sounds.", tags: [ "ambient" ],
               byte_size: MP3.bytesize, duration: 361.2, wave: [ 0, 40, 100, 12 ], cover: upload(JPEG), cover_small: upload(SMALL_JPEG) }
      PublishedPiece.announce(users(:owner), form).tap do |piece|
        raise piece.errors.full_messages.to_sentence unless piece.persisted?
        piece.receive(StringIO.new(MP3), offset: 0, length: MP3.bytesize)
      end
    end

    # A piece anyone can play live, with no audio beside it: announced and sent whole.
    def publish_playable
      form = { uid: "a-playable-piece-on-the-radio", title: "Tide table", kind: "playable", byte_size: AMBIENT.bytesize, duration: 32 }
      PublishedPiece.announce(users(:other), form).tap do |piece|
        raise piece.errors.full_messages.to_sentence unless piece.persisted?
        piece.receive(StringIO.new(AMBIENT), offset: 0, length: AMBIENT.bytesize)
      end
    end

    # A picture as a form carries it.
    def upload(bytes)
      Rack::Test::UploadedFile.new(StringIO.new(bytes), "image/jpeg", original_filename: "cover.jpg")
    end

    # The site's host names, as Kamal hands them over in production (config/deploy.yml).
    def with_hosts(*names)
      previous, ENV["APP_HOSTS"] = ENV["APP_HOSTS"], names.join(",")
      yield
    ensure
      ENV["APP_HOSTS"] = previous
    end
end
