require "test_helper"
require "test_helpers/desktop_build_test_helper"

class WelcomesControllerTest < ActionDispatch::IntegrationTest
  include DesktopBuildTestHelper

  # What the process that renders on the server hands back, as the test's stand-in says it.
  RENDERED = %(<div id="app" data-server-rendered="true">rendered on the server</div>)
  # What it adds for a page that was handed the way to the Mac app, as the page itself does.
  WAY_TO_THE_MAC_APP = %(<a href="/download">Download it</a>)

  test "nobody is told where the Mac app is until there is a disk image to download" do
    get welcome_path
    assert inertia_props["props"].key?("macApp")
    assert_nil inertia_props["props"]["macApp"]

    announce_build
    publish_update
    get welcome_path
    assert_nil inertia_props["props"]["macApp"]

    publish_build
    get welcome_path
    assert_equal({ "url" => "/download" }, inertia_props["props"]["macApp"])
  end

  # A rendering is kept under everything the page was handed, where the Mac app is among it
  # (InertiaRails::SSRRenderer). So the page with the way to the download and the page without
  # it are two renderings, each made once, and neither is handed out for the other.
  test "a rendering with the way to the Mac app is kept apart from one without it" do
    # One piece, so that every visit is the same page but for the Mac app.
    asked = stub_const(WelcomesController, :PIECES, 1) do
      keeping_renderings do
        rendering do
          2.times do
            get welcome_path
            assert_includes response.body, RENDERED
            assert_not_includes response.body, WAY_TO_THE_MAC_APP
          end

          publish_build
          2.times do
            get welcome_path
            assert_includes response.body, RENDERED + WAY_TO_THE_MAC_APP
          end

          # The build is gone again: the visitor is handed the page that was kept without the way to it.
          DesktopBuild.destroy_all
          get welcome_path
          assert_includes response.body, RENDERED
          assert_not_includes response.body, WAY_TO_THE_MAC_APP
        end
      end
    end

    assert_equal [ nil, { "url" => "/download" } ], asked.map { |page| page["props"]["macApp"] }
    # The page is not told who its visitor is.
    assert asked.none? { |page| page["props"].key?("inside") }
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

  test "a browser that is signed in gets the instrument at the front door, and the landing page at its own address" do
    sign_in_as users(:owner)

    get root_path
    assert_equal "live/index", inertia_props["component"]

    get welcome_path
    assert_response :success
    assert_equal "welcome/show", inertia_props["component"]
  end

  test "a stranger gets the instrument at the front door, and the landing page at its own address" do
    get root_path
    assert_equal "live/index", inertia_props["component"]

    get welcome_path
    assert_response :success
    assert_equal "welcome/show", inertia_props["component"]
  end

  test "an owner-only site keeps its front door shut" do
    with_owner_only do
      get root_path
      assert_redirected_to new_session_path
    end
  end

  test "the head says what the page is without waiting for a script" do
    get welcome_path

    assert_select "html[lang=en][data-lm-theme=graphite]"
    assert_select "title", WelcomesController::TITLE
    assert_select "meta[name=description][content=?]", WelcomesController::DESCRIPTION
    assert_select "link[rel=canonical][href=?]", root_url
    assert_select "meta[property='og:image'][content=?]", "http://www.example.com/welcome.jpg"
  end

  test "the page answers a browser too old for the instrument, and what reads a link to preview it" do
    TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
      get welcome_path, headers: { "User-Agent" => user_agent }

      assert_response :success, name
      assert_equal "welcome/show", inertia_props["component"], name
      assert_select "title", WelcomesController::TITLE
      assert_select "meta[property='og:title']"
      assert_select "meta[property='og:image']"
    end
  end

  test "the instrument still turns such a browser away" do
    TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
      get root_path, headers: { "User-Agent" => user_agent }
      assert_response :not_acceptable, name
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
  end

  test "it is rendered on the server, and the instrument is not" do
    asked = rendering do
      get welcome_path
      assert_includes response.body, RENDERED

      get root_path
      assert_not_includes response.body, RENDERED
    end

    assert_equal "welcome/show", asked.sole["component"]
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

  test "it goes out for the browser to render when the rendering cannot be read" do
    asked = rendering(answer: '{"head":[') do
      get welcome_path

      assert_response :success
      assert_select "div#app:not([data-server-rendered])"
    end

    assert_equal "welcome/show", asked.sole["component"]
  end

  test "it goes out for the browser to render when the rendering cannot be kept" do
    full = ActiveSupport::Cache::MemoryStore.new
    def full.fetch(...) = super.then { raise ActiveRecord::StatementInvalid, "database or disk is full" }

    asked = keeping_renderings(full) do
      rendering do
        get welcome_path

        assert_response :success
        assert_select "div#app:not([data-server-rendered])"
      end
    end

    assert_equal "welcome/show", asked.sole["component"]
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
    end

    assert_equal [ "/welcome" ], asked.map { |page| page["url"] }
  end

  test "reading the page starts no session, so a reader that keeps no cookies is sent none" do
    get welcome_path
    assert_response :success
    assert_nil response.headers["Set-Cookie"]

    get welcome_path
    assert_response :success
    assert_nil response.headers["Set-Cookie"]
  end

  test "nor is it sent any where forged requests are refused, as they are in production" do
    with_forgery_protection do
      get welcome_path
      assert_response :success
      assert_nil response.headers["Set-Cookie"]

      get welcome_path
      assert_response :success
      assert_nil response.headers["Set-Cookie"]

      post invite_requests_path, params: { email_address: "someone@example.com" }, headers: { "Referer" => welcome_url }
      follow_redirect!
      assert_equal InviteRequestsController::THANKS, inertia_props["flash"]["notice"]
    end
  end

  test "an owner-only site has no landing page at its own address either" do
    with_owner_only do
      get welcome_path
      assert_redirected_to new_session_path
    end
  end

  private
    # Stands in for the Node process: answers each page it is asked to render with RENDERED,
    # and with WAY_TO_THE_MAC_APP after it for a page that was handed one, and returns the
    # pages it was asked for. Given an answer, it says that instead, as it is.
    def rendering(answer: nil)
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
          said = answer || { head: [], body: RENDERED + (asked.last.dig("props", "macApp") ? WAY_TO_THE_MAC_APP : "") }.to_json
          client.write "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: #{said.bytesize}\r\nConnection: close\r\n\r\n#{said}"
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
    def keeping_renderings(store = ActiveSupport::Cache::MemoryStore.new)
      held, Rails.cache = Rails.cache, store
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
