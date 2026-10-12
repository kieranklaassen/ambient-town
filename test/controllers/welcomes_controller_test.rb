require "test_helper"
require "test_helpers/desktop_build_test_helper"

class WelcomesControllerTest < ActionDispatch::IntegrationTest
  include DesktopBuildTestHelper

  PASSWORD = "let me in"
  # What the process that renders on the server hands back, as the test's stand-in says it.
  RENDERED = %(<div id="app" data-server-rendered="true">rendered on the server</div>)
  # What it adds for a page that was handed the way to the Mac app, as the page itself does.
  WAY_TO_THE_MAC_APP = %(<a href="/download">Download it</a>)

  test "a stranger at the front door is shown the landing page, not asked for the password" do
    with_early_access do
      get root_path

      assert_response :success
      assert_equal "welcome/show", inertia_props["component"]
      assert_equal false, inertia_props["props"]["inside"]
    end
  end

  test "a stranger is not told where the Mac app is while it is behind the code" do
    publish_build

    with_early_access do
      get root_path

      assert_equal false, inertia_props["props"]["inside"]
      assert inertia_props["props"].key?("macApp")
      assert_nil inertia_props["props"]["macApp"]
    end
  end

  test "a stranger is told where the Mac app is where it is for anyone" do
    publish_build

    with_early_access do
      with_mac_app_for_anyone do
        get root_path

        assert_equal "welcome/show", inertia_props["component"]
        assert_equal false, inertia_props["props"]["inside"]
        assert_equal({ "url" => "/download" }, inertia_props["props"]["macApp"])

        get download_path
        assert_response :success
      end
    end
  end

  test "nobody is told where the Mac app is until there is a disk image to download" do
    with_early_access do
      with_mac_app_for_anyone do
        get root_path
        assert_nil inertia_props["props"]["macApp"]

        announce_build
        publish_update
        get root_path
        assert_nil inertia_props["props"]["macApp"]

        publish_build
        get root_path
        assert_equal({ "url" => "/download" }, inertia_props["props"]["macApp"])
      end
    end
  end

  test "a visitor who has been let in is told where the Mac app is, switch or no switch" do
    publish_build

    get welcome_path
    assert_equal({ "url" => "/download" }, inertia_props["props"]["macApp"])

    with_early_access do
      post early_access_path, params: { password: PASSWORD }
      get welcome_path
      assert_equal true, inertia_props["props"]["inside"]
      assert_equal({ "url" => "/download" }, inertia_props["props"]["macApp"])

      reset!
      sign_in_as users(:other)
      get welcome_path
      assert_equal({ "url" => "/download" }, inertia_props["props"]["macApp"])
    end
  end

  # A rendering is kept under everything the page was handed, where the Mac app is among it
  # (InertiaRails::SSRRenderer). So the page with the way to the download and the page without
  # it are two renderings, each made once, and neither is handed out for the other.
  test "a rendering with the way to the Mac app is kept apart from one without it" do
    publish_build

    # One piece, so that every visit is the same page but for the Mac app.
    asked = stub_const(WelcomesController, :PIECES, 1) do
      with_early_access do
        keeping_renderings do
          rendering do
            2.times do
              get root_path
              assert_includes response.body, RENDERED
              assert_not_includes response.body, WAY_TO_THE_MAC_APP
            end

            with_mac_app_for_anyone do
              2.times do
                get root_path
                assert_includes response.body, RENDERED + WAY_TO_THE_MAC_APP
              end
            end

            # The switch is off again, and then the build is gone with the switch on: either
            # way the visitor is handed the page that was kept without the way to it.
            get root_path
            assert_not_includes response.body, WAY_TO_THE_MAC_APP

            DesktopBuild.destroy_all
            with_mac_app_for_anyone do
              get root_path
              assert_includes response.body, RENDERED
              assert_not_includes response.body, WAY_TO_THE_MAC_APP
            end
          end
        end
      end
    end

    assert_equal [ nil, { "url" => "/download" } ], asked.map { |page| page["props"]["macApp"] }
    assert_equal [ false, false ], asked.map { |page| page["props"]["inside"] }
  end

  test "each visit is drawn one of the pieces the page has" do
    made = JSON.parse(Rails.root.join("app/frontend/pages/welcome/pieces/pieces.json").read)
    assert_equal made["pieces"].size, WelcomesController::PIECES

    drawn = 30.times.map do
      get welcome_path
      inertia_props["props"]["piece"]
    end

    assert drawn.all? { |piece| (0...WelcomesController::PIECES).cover?(piece) }, drawn.inspect
    assert_operator drawn.uniq.size, :>, 1
  end

  test "every other page still leads a stranger to the password, but for the one an account signs in on" do
    with_early_access do
      [ download_path, invite_requests_path ].each do |path|
        get path
        assert_redirected_to new_early_access_path
      end

      get new_session_path
      assert_response :success
    end
  end

  test "a browser that is signed in is no stranger: it gets the instrument at the front door without the password" do
    with_early_access do
      sign_in_as users(:owner)

      get root_path
      assert_equal "live/index", inertia_props["component"]

      get welcome_path
      assert_equal true, inertia_props["props"]["inside"]
    end
  end

  test "a browser that has been let in gets the instrument at the front door, and the landing page at its own address" do
    with_early_access do
      post early_access_path, params: { password: PASSWORD }

      get root_path
      assert_equal "live/index", inertia_props["component"]

      get welcome_path
      assert_response :success
      assert_equal "welcome/show", inertia_props["component"]
      assert_equal true, inertia_props["props"]["inside"]
    end
  end

  test "with no password set the front door is the instrument, and the landing page is still at its own address" do
    get root_path
    assert_equal "live/index", inertia_props["component"]

    get welcome_path
    assert_response :success
    assert_equal true, inertia_props["props"]["inside"]
  end

  test "a password that has been changed makes a stranger of a browser that had the old one" do
    with_early_access { post early_access_path, params: { password: PASSWORD } }

    with_early_access("another one") do
      get root_path
      assert_equal "welcome/show", inertia_props["component"]
      assert_equal false, inertia_props["props"]["inside"]
    end
  end

  test "an owner-only site keeps its front door shut" do
    with_early_access do
      with_owner_only do
        get root_path
        assert_redirected_to new_early_access_path
      end
    end
  end

  test "the head says what the page is without waiting for a script" do
    get welcome_path

    assert_select "html[lang=en][data-lm-theme=graphite]"
    assert_select "title", WelcomesController::TITLE
    assert_select "meta[name=description][content=?]", WelcomesController::DESCRIPTION
    assert_select "link[rel=canonical][href=?]", root_url
    assert_select "meta[property='og:image'][content=?]", "http://www.example.com/welcome.jpg"
    assert Rails.public_path.join("welcome.jpg").file?
  end

  test "the door answers a browser too old for the instrument, and what reads a link to preview it" do
    with_early_access do
      TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
        get root_path, headers: { "User-Agent" => user_agent }

        assert_response :success, name
        assert_equal "welcome/show", inertia_props["component"], name
        assert_select "title", WelcomesController::TITLE
        assert_select "meta[property='og:title']"
        assert_select "meta[property='og:image']"
      end
    end
  end

  test "the instrument and the way in to it still turn such a browser away" do
    TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
      get root_path, headers: { "User-Agent" => user_agent }
      assert_response :not_acceptable, name

      with_early_access do
        get new_early_access_path, headers: { "User-Agent" => user_agent }
        assert_response :not_acceptable, name
      end
    end
  end

  test "the stylesheet is written into the page, and the typeface is asked for ahead of it" do
    get welcome_path

    assert_select "style", /--lm-bg: ?#232826/
    assert_select "link[rel=stylesheet]", count: 0
    assert_select "link[rel=preload][as=font][crossorigin=anonymous]" do |links|
      assert_match %r{\A/vite-test/assets/jost-latin-wght-normal-.+\.woff2\z}, links.sole["href"]
    end
  end

  test "a query is dropped, so every address is one page and one kept rendering" do
    get welcome_path(from: "somewhere")
    assert_redirected_to welcome_path

    with_early_access do
      get "/?from=somewhere"
      assert_redirected_to "/"
    end
  end

  test "it is rendered on the server, and the instrument is not" do
    asked = rendering do
      get welcome_path
      assert_includes response.body, RENDERED

      get root_path
      assert_not_includes response.body, RENDERED
    end

    assert_equal "welcome/show", asked.sole["component"]
    assert_equal true, asked.sole["props"]["inside"]
  end

  test "it goes out for the browser to render when nothing renders it on the server" do
    with_renderer_at "http://127.0.0.1:#{closed_port}" do
      get welcome_path

      assert_response :success
      assert_select "div#app:not([data-server-rendered])"
      assert_equal "welcome/show", inertia_props["component"]
    end
  end

  test "it does not wait on a render process that is up and says nothing" do
    silent = TCPServer.new("127.0.0.1", 0)
    patience, RenderedWithinAMoment.patience = RenderedWithinAMoment.patience, 0.2.seconds

    with_renderer_at "http://127.0.0.1:#{silent.addr[1]}" do
      asked_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      get welcome_path

      assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - asked_at, :<, 2
      assert_response :success
      assert_select "div#app:not([data-server-rendered])"
    end
  ensure
    RenderedWithinAMoment.patience = patience
    silent&.close
  end

  test "an address written another way is sent to the page's own, and nothing is rendered for it" do
    asked = rendering do
      get welcome_path
      assert_includes response.body, RENDERED

      get "/welcome/"
      assert_redirected_to welcome_path

      get "/welcome", env: { "PATH_INFO" => "//welcome" }
      assert_redirected_to welcome_path

      get "/welcome.txt"
      assert_response :not_found

      with_early_access do
        get "/", env: { "PATH_INFO" => "//" }
        assert_redirected_to "/"
      end
    end

    assert_equal [ "/welcome" ], asked.map { |page| page["url"] }
  end

  test "reading the page starts no session, so a reader that keeps no cookies is sent none" do
    get welcome_path
    assert_response :success
    assert_nil response.headers["Set-Cookie"]

    with_early_access do
      get "/"
      assert_response :success
      assert_nil response.headers["Set-Cookie"]
    end
  end

  test "nor is it sent any where forged requests are refused, as they are in production" do
    with_forgery_protection do
      get welcome_path
      assert_response :success
      assert_nil response.headers["Set-Cookie"]

      with_early_access do
        get "/"
        assert_response :success
        assert_nil response.headers["Set-Cookie"]

        post invite_requests_path, params: { email_address: "someone@example.com" }, headers: { "Referer" => root_url }
        follow_redirect!
        assert_equal InviteRequestsController::THANKS, inertia_props["flash"]["notice"]
      end
    end
  end

  test "an owner-only site has no landing page at its own address either" do
    with_owner_only do
      get welcome_path
      assert_redirected_to new_session_path

      with_early_access do
        get welcome_path
        assert_redirected_to new_early_access_path
      end
    end
  end

  private
    # Stands in for the Node process: answers each page it is asked to render with RENDERED,
    # and with WAY_TO_THE_MAC_APP after it for a page that was handed one, and returns the
    # pages it was asked for.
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
          answer = { head: [], body: RENDERED + (asked.last.dig("props", "macApp") ? WAY_TO_THE_MAC_APP : "") }.to_json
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
    # keeps them, and whatever renders pages on this machine is left out of the test.
    def with_renderer_at(url)
      kept = WelcomesController._inertia_configuration
      WelcomesController.instance_variable_set :@_inertia_configuration,
        kept.merge(InertiaRails::Configuration.new(ssr_url: url, ssr_bundle: nil))
      yield
    ensure
      WelcomesController.instance_variable_set :@_inertia_configuration, kept
    end

    def closed_port
      server = TCPServer.new("127.0.0.1", 0)
      server.addr[1]
    ensure
      server.close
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
