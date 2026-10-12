require "test_helper"
require "test_helpers/desktop_build_test_helper"

class DesktopUpdatesControllerTest < ActionDispatch::IntegrationTest
  include DesktopBuildTestHelper

  # What a copy of the app says of itself when it asks: one made well before the builds here,
  # on a Mac with an Apple chip, pairing on the site's own number.
  COPY = { platform: "darwin", arch: "arm64", built_at: "2026-10-01T08:00:00.000Z", compat: 4, commit: "0123abc" }.freeze
  # When the builds here were made, and when they were published.
  BUILT = "2026-10-12T19:30:00.000Z"
  PUBLISHED = Time.utc(2026, 10, 12, 19, 41, 7)
  # What an answer says of where the file is, and only to a caller who may download it.
  FETCH = %w[ feed url name pub_date ].freeze

  # The site's number is the page's own (StationCompat). The tests say it, so that raising
  # the number in compat.ts changes none of them.
  setup do
    @owner = User.owner
    @held_compat, StationCompat.number = StationCompat.number, 4
  end

  teardown { StationCompat.number = @held_compat }

  test "with nothing published, a copy is told of nothing" do
    ask

    assert_response :no_content
    assert_empty response.body
    assert_nil response.headers["Set-Cookie"]
  end

  test "a copy as new as the build, or newer, is told of nothing" do
    publish_image
    publish_archive

    ask built_at: BUILT
    assert_response :no_content

    ask built_at: "2026-10-12T19:30:00.001Z"
    assert_response :no_content

    ask built_at: "2026-10-12T19:29:59.999Z"
    assert_response :success
  end

  test "a copy that is not on a Mac is told of nothing" do
    publish_image
    publish_archive

    [ "win32", "linux", "Darwin", "", nil, [ "darwin" ] ].each do |platform|
      ask platform: platform

      assert_response :no_content, platform.inspect
    end
  end

  test "a copy that does not say when it was made, or says no time, is told of nothing" do
    publish_image
    publish_archive

    [ nil, "", "yesterday", "2026-10-01", "1760000000", [ COPY[:built_at] ], { at: COPY[:built_at] } ].each do |built_at|
      ask built_at: built_at

      assert_response :no_content, built_at.inspect
    end
  end

  test "with a disk image alone, a copy is told only where the newer build is" do
    publish_image

    ask

    assert_response :success
    assert_equal "application/json", response.media_type
    assert_equal({ "version" => "0.1.0", "commit" => "1739dd4c0ffee1739dd4c0ffee1739dd4c0ffee0", "built_at" => BUILT,
      "published_at" => "2026-10-12T19:41:07Z", "notarized" => true, "compat" => 4, "page" => "http://www.example.com/download",
      "needed" => false }, response.parsed_body)
    assert_nil response.headers["Set-Cookie"]
  end

  test "with an update archive, a copy is told where its updater fetches it, by a pass" do
    publish_image
    archive = publish_archive

    ask

    assert_response :success
    answer = response.parsed_body
    assert_equal({ "version" => "0.1.0", "commit" => "1739dd4c0ffee1739dd4c0ffee1739dd4c0ffee0", "built_at" => BUILT,
      "published_at" => "2026-10-12T19:41:07Z", "notarized" => true, "compat" => 4, "page" => "http://www.example.com/download",
      "needed" => false, "name" => "Ambient Town 0.1.0 (1739dd4)", "pub_date" => "2026-10-12T19:41:07Z" }, answer.except("feed", "url"))
    assert_equal %w[ version commit built_at published_at notarized compat page needed feed url name pub_date ], answer.keys

    url = URI(answer["url"])
    pass = Rack::Utils.parse_query(url.query).fetch("pass")
    assert_equal "http://www.example.com/desktop_builds/#{archive.id}", "#{url.scheme}://#{url.host}#{url.path}"
    assert archive.passed_by?(pass)

    feed = URI(answer["feed"])
    assert_equal "http://www.example.com/desktop_update", "#{feed.scheme}://#{feed.host}#{feed.path}"
    assert_equal({ "platform" => "darwin", "arch" => "arm64", "built_at" => COPY[:built_at], "compat" => "4", "pass" => pass },
      Rack::Utils.parse_query(feed.query))
  end

  test "the facts are the update archive's where it is handed over, and the disk image's where it is not" do
    publish_image version: "0.1.0", notarized: false
    publish_archive version: "0.1.1", notarized: true

    ask
    assert_equal [ "0.1.1", true, "Ambient Town 0.1.1 (1739dd4)" ], response.parsed_body.values_at("version", "notarized", "name")

    with_early_access do
      ask
      assert_equal [ "0.1.0", false ], response.parsed_body.values_at("version", "notarized")
      assert_told_of_no_file
    end
  end

  # Electron's updater asks again by itself, with the address it was handed and nothing else:
  # no token and no cookie. It is told what the app was told, and fetches the file it names.
  test "the address a signed-in copy is handed answers its updater, which sends no sign-in, and so does the file's" do
    publish_image
    publish_archive
    token = device_token

    with_early_access do
      ask headers: bearer(token)
      told = response.parsed_body

      updater = open_session
      updater.get told.fetch("feed")
      assert_equal 200, updater.response.status
      assert_equal told.except(*FETCH), updater.response.parsed_body.except(*FETCH)
      assert_equal told.values_at("name", "pub_date"), updater.response.parsed_body.values_at("name", "pub_date")

      updater.get updater.response.parsed_body.fetch("url")
      assert_equal 200, updater.response.status
      assert_equal ARCHIVE, updater.response.body
      assert_equal "application/zip", updater.response.media_type
    end
  end

  test "while the site is in early access, a stranger's copy is told where the newer build is, and of no file" do
    publish_image
    publish_archive

    with_early_access do
      ask

      assert_response :success
      assert_equal({ "version" => "0.1.0", "commit" => "1739dd4c0ffee1739dd4c0ffee1739dd4c0ffee0", "built_at" => BUILT,
        "published_at" => "2026-10-12T19:41:07Z", "notarized" => true, "compat" => 4, "page" => "http://www.example.com/download",
        "needed" => false }, response.parsed_body)
    end
  end

  test "the file is handed over in early access where the Mac app is for anyone" do
    publish_image
    archive = publish_archive

    with_early_access do
      with_mac_app_for_anyone do
        ask

        assert_told_where_to_fetch archive
      end
    end
  end

  test "the file is handed over to a browser that gave the code, and to one that is signed in" do
    publish_image
    archive = publish_archive

    with_early_access do
      post early_access_path, params: { password: "let me in" }
      ask
      assert_told_where_to_fetch archive

      reset!
      ask
      assert_told_of_no_file

      sign_in_as users(:other)
      ask
      assert_told_where_to_fetch archive
    end
  end

  test "the file is handed over to a copy that is signed in, by its token" do
    publish_image
    archive = publish_archive
    token = device_token

    with_early_access do
      ask headers: bearer(token)

      assert_told_where_to_fetch archive
    end
  end

  test "the file is handed over to whoever shows a pass for that very archive" do
    publish_image
    archive = publish_archive

    with_early_access do
      ask pass: archive.pass

      assert_told_where_to_fetch archive
    end
  end

  test "a pass does not last longer for being shown: whoever is here on one is handed the same one back" do
    publish_image
    archive = publish_archive

    with_early_access do
      pass = archive.pass

      travel 50.minutes
      ask pass: pass
      assert_told_where_to_fetch archive
      assert_equal [ pass ], %w[ feed url ].map { |address| Rack::Utils.parse_query(URI(response.parsed_body[address]).query)["pass"] }.uniq

      travel 11.minutes
      ask pass: pass
      assert_told_of_no_file
    end
  end

  test "a pass that is for another build, that has ended, or that is none hands over no file" do
    image = publish_image
    earlier = travel_to(PUBLISHED) { publish_update(OTHER_ARCHIVE, built_at: "2026-10-11T19:30:00.000Z") }
    replaced = earlier.pass
    archive = publish_archive
    ended = archive.pass

    with_early_access do
      [ replaced, image.pass, archive.signed_id, archive.signed_id(purpose: :device), "not a pass", "" ].each do |pass|
        ask pass: pass

        assert_response :success
        assert_told_of_no_file
      end

      travel 61.minutes
      ask pass: ended
      assert_told_of_no_file

      ask pass: archive.pass
      assert_told_where_to_fetch archive
    end
  end

  # A copy forgets its sign-in on a 401 and on nothing else. This question takes no sign-in,
  # so a token that has ended is one the copy keeps, to find ended where it matters.
  test "a copy whose sign-in has ended is answered as one that never signed in, and not told to sign in" do
    publish_image
    archive = publish_archive
    token = device_token
    delete device_path, headers: bearer(token)

    ask headers: bearer(token)
    assert_told_where_to_fetch archive

    with_early_access do
      ask headers: bearer(token)

      assert_response :success
      assert_told_of_no_file
    end

    ask headers: bearer("not a token")
    assert_response :success
  end

  test "where the file is not handed over and no disk image is newer, a copy is told of nothing" do
    travel_to(PUBLISHED) { publish_build(built_at: "2026-09-01T08:00:00.000Z") }
    archive = publish_archive

    with_early_access do
      ask
      assert_response :no_content

      ask pass: archive.pass
      assert_told_where_to_fetch archive
    end
  end

  test "a build made for a later site than this one is held back until the site is that one" do
    publish_image compat: 5
    archive = publish_archive compat: 5

    ask
    assert_response :no_content

    with_station_compat(5) do
      ask compat: 5
      assert_told_where_to_fetch archive
      assert_equal 5, response.parsed_body["compat"]
    end
  end

  test "an update archive that is held back leaves the disk image to be told of" do
    publish_image
    publish_archive compat: 5

    ask

    assert_response :success
    assert_equal 4, response.parsed_body["compat"]
    assert_told_of_no_file
  end

  test "nothing is held back where the site cannot read its number, or the build says none" do
    publish_image compat: nil
    archive = publish_archive compat: 99

    with_station_compat(nil) do
      ask

      assert_told_where_to_fetch archive
      assert_equal false, response.parsed_body["needed"]
    end
  end

  test "a copy with an earlier number than the site's is told that it needs the newer build" do
    publish_image
    publish_archive

    { 3 => true, 1 => true, 4 => false, 5 => false, nil => false, "" => false, "three" => false, "-1" => false, [ 3 ] => false }.each do |compat, needed|
      ask compat: compat

      assert_response :success
      assert_equal needed, response.parsed_body["needed"], compat.inspect
    end

    with_station_compat(nil) do
      ask compat: 3
      assert_equal false, response.parsed_body["needed"]
    end
  end

  test "a copy that needs the newer build is told so where it is told of no file too" do
    publish_image

    with_early_access do
      ask compat: 3

      assert_equal true, response.parsed_body["needed"]
      assert_told_of_no_file
    end
  end

  test "a build is told of only to a copy on chips it runs on" do
    publish_image
    archive = publish_archive arch: "arm64", filename: "Ambient-Town-mac-arm64.zip"

    ask arch: "arm64"
    assert_told_where_to_fetch archive

    # The disk image is universal, so a copy on an Intel chip is told of that, and of no file.
    [ "x64", "ia32", nil ].each do |arch|
      ask arch: arch

      assert_response :success, arch.inspect
      assert_told_of_no_file
    end
  end

  test "a build for the other chip alone is nothing to a copy" do
    publish_image arch: "x64", filename: "Ambient-Town-mac-x64.dmg"
    publish_archive arch: "x64", filename: "Ambient-Town-mac-x64.zip"

    ask arch: "arm64"
    assert_response :no_content

    ask arch: "x64"
    assert_response :success
  end

  test "a disk image from before a build said when it was made is placed by when it was published" do
    image = travel_to(PUBLISHED) { publish_build }

    ask built_at: "2026-10-12T19:41:06Z"
    assert_response :success
    assert_equal [ nil, "2026-10-12T19:41:07Z" ], response.parsed_body.values_at("built_at", "published_at")
    assert_nil image.built_at

    ask built_at: "2026-10-12T19:41:07Z"
    assert_response :no_content
  end

  test "a build that did not say when it was made is nothing new to a copy made from its commit" do
    image = travel_to(PUBLISHED) { publish_build }

    # The copy was made before the build was published, as every copy of a build is.
    ask commit: image.commit
    assert_response :no_content
    ask commit: image.commit.first(7)
    assert_response :no_content

    # A copy from another commit, and one that says none, are told of it.
    ask commit: "0123abc"
    assert_response :success
    ask commit: nil
    assert_response :success
    ask commit: "not a commit"
    assert_response :success
  end

  test "a build that said when it was made is newer than an earlier copy from the same commit" do
    image = publish_image

    ask commit: image.commit
    assert_response :success
  end

  test "a build still arriving is not told of" do
    announce_build(built_at: BUILT)
    announce_update(built_at: BUILT)

    ask

    assert_response :no_content
  end

  test "a build made outside a checkout is told of without a commit" do
    publish_image commit: ""
    publish_archive commit: ""

    ask

    assert_nil response.parsed_body["commit"]
    assert_equal "Ambient Town 0.1.0", response.parsed_body["name"]
  end

  test "it answers whatever asks, by any name" do
    publish_image

    [ *TOO_OLD_FOR_THE_INSTRUMENT.values, "Ambient%20Town/0.1.0 CFNetwork/1494.0.7 Darwin/23.4.0", "" ].each do |user_agent|
      ask headers: { "User-Agent" => user_agent }

      assert_response :success, user_agent
    end
  end

  test "it answers in JSON whatever it is asked for as" do
    publish_image

    ask headers: { "Accept" => "text/html" }

    assert_response :success
    assert_equal "application/json", response.media_type
  end

  test "on a site that is its owner's alone it is behind the sign-in, and behind the code where there is one" do
    publish_image
    publish_archive

    with_owner_only do
      ask
      assert_response :unauthorized
      assert_equal({ "error" => AccountEndpoint::SIGN_IN }, response.parsed_body)

      with_early_access do
        ask
        assert_response :forbidden
        assert_equal({ "error" => EarlyAccessGate::LOCKED }, response.parsed_body)

        with_mac_app_for_anyone do
          ask
          assert_response :forbidden
        end
      end
    end
  end

  # The file there needs the owner's sign-in (DesktopBuildsController), which the app's
  # updater does not send. So the owner's copy is told where the page is, and of no file.
  test "on a site that is its owner's alone the owner's copy is told where the newer build is, and of no file" do
    publish_image
    archive = publish_archive
    owner, other = device_token, device_token(users(:other))
    ended = device_token
    delete device_path, headers: bearer(ended)

    with_owner_only do
      ask headers: bearer(owner)
      assert_response :success
      assert_equal "http://www.example.com/download", response.parsed_body["page"]
      assert_told_of_no_file

      ask headers: bearer(owner), pass: archive.pass
      assert_told_of_no_file

      ask headers: bearer(other)
      assert_response :forbidden

      ask headers: bearer(ended)
      assert_response :unauthorized

      ask pass: archive.pass
      assert_response :unauthorized
    end
  end

  test "a sixty-first look within a minute is turned away in a sentence" do
    publish_image

    with_looks_counted do
      60.times do
        ask
        assert_response :success
      end

      ask
      assert_response :too_many_requests
      assert_equal({ "error" => DesktopUpdatesController::TOO_MANY }, response.parsed_body)
    end
  end

  private
    # A copy of the app asks. What it says of itself is COPY, but for what a test says otherwise.
    def ask(headers: {}, **said)
      get desktop_update_path(COPY.merge(said).compact), headers: { "Accept" => "application/json" }.merge(headers)
    end

    # The disk image and the update archive of one build: made at BUILT for the site's own
    # number, checked by Apple, and published at PUBLISHED.
    def publish_image(**attributes)
      travel_to(PUBLISHED) { publish_build(built_at: BUILT, compat: 4, notarized: true, **attributes) }
    end

    def publish_archive(**attributes)
      travel_to(PUBLISHED) { publish_update(built_at: BUILT, compat: 4, notarized: true, **attributes) }
    end

    # The answer says where the updater fetches that archive, with a pass that is good for it.
    def assert_told_where_to_fetch(archive)
      assert_response :success
      answer = response.parsed_body
      assert_equal FETCH, answer.keys & FETCH

      pass = Rack::Utils.parse_query(URI(answer["url"]).query)["pass"]
      assert_equal desktop_build_path(archive), URI(answer["url"]).path
      assert archive.passed_by?(pass)
      assert_equal pass, Rack::Utils.parse_query(URI(answer["feed"]).query)["pass"]
    end

    # The answer names the page and nothing a file could be fetched by.
    def assert_told_of_no_file
      assert_equal download_url, response.parsed_body["page"]
      assert_empty response.parsed_body.keys & FETCH
      assert_no_match(/pass|desktop_builds/, response.body)
    end

    def bearer(token)
      { "Authorization" => "Bearer #{token}" }
    end

    # A fixture's password is "password". The owner is made by the app, with the app's own.
    def device_token(user = @owner)
      post device_path, params: { email_address: user.email_address, password: user == @owner ? "ambient-live" : "password" }, as: :json
      response.parsed_body.fetch("token")
    end

    # As production is set: there is a cache to count looks in. The test environment has none.
    def with_looks_counted
      counting = ActiveSupport::Cache::MemoryStore.new
      held = DesktopUpdatesController.cache_store
      held.define_singleton_method(:increment) { |*arguments, **options| counting.increment(*arguments, **options) }
      yield
    ensure
      held.singleton_class.send(:remove_method, :increment)
    end
end
