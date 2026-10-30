require "test_helper"

# The town demo and the set player it holds in a frame: two pages of the static build
# (standalone/), served by the site.
class TownsControllerTest < ActionDispatch::IntegrationTest
  PASSWORD = "let me in"

  test "the town is the static build's page, with the script the site's own build made of it" do
    get town_path

    assert_response :success
    assert_equal "text/html; charset=utf-8", response.headers["Content-Type"]
    assert_select "title", "A small town: a piece played by a game"
    assert_select "canvas#world"
    assert_select "script[src$='.ts']", count: 0
    assert_select "script[type=module]" do |scripts|
      assert_match %r{\A/vite-test/assets/town-.+\.js\z}, scripts.sole["src"]
    end
  end

  test "the player is the static build's page too, beside the town where the town asks for it" do
    get town_path
    asked = URI.join(town_url, "./player.html").path
    assert_equal player_path, asked

    get asked

    assert_response :success
    assert_select "title", "Ambient Town player"
    assert_select "canvas#field"
    assert_select "script[src$='.ts']", count: 0
    assert_select "script[type=module]" do |scripts|
      assert_match %r{\A/vite-test/assets/player-.+\.js\z}, scripts.sole["src"]
    end
  end

  test "on the site both are set in the app's own typeface, which the static build's pages name and do not carry" do
    [ town_path, player_path ].each do |path|
      get path

      assert_select "link[rel=stylesheet]" do |sheets|
        sheet = Rails.public_path.join(sheets.sole["href"].delete_prefix("/")).read
        assert_match(/font-family:\s*["']?Jost Variable/, sheet, path)
      end
    end
  end

  test "every page of the static build names its script as the site looks for it" do
    %w[ demo player screen ].each do |page|
      markup = Rails.root.join("standalone", "#{page}.html").read
      assert_equal 1, markup.scan(StandalonePage::SCRIPT).size, page
    end
  end

  test "the town leads to Ambient Town where it is live" do
    get town_path

    assert_select "header a[href=?][target=_blank][rel=noopener]", "https://ambient.town/", text: "Ambient Town"
  end

  test "a stranger is given neither: they are behind early access, as the landing page that frames the town is" do
    with_early_access do
      [ town_path, player_path, "#{town_path}?frame&play" ].each do |path|
        get path
        assert_redirected_to new_early_access_path, path
      end
    end
  end

  test "the password leads a stranger back to the one they asked for, with what the address asked of it" do
    [ town_url, player_url, "#{town_url}?frame&play" ].each do |address|
      with_early_access do
        get address
        post early_access_path, params: { password: PASSWORD }
        assert_redirected_to address

        follow_redirect!
        assert_response :success, address
      end
      reset!
    end
  end

  test "a browser that has been let in is given both, and the town in a frame as the landing page asks for it" do
    with_early_access do
      let_in_by_early_access

      [ town_path, player_path, "#{town_path}?frame&play" ].each do |path|
        get path
        assert_response :success, path
      end
    end
  end

  test "both are isolated, as the engine needs, and may be held in a frame by this site alone" do
    [ town_path, player_path ].each do |path|
      get path

      assert_equal "same-origin", response.headers["Cross-Origin-Opener-Policy"], path
      assert_equal "credentialless", response.headers["Cross-Origin-Embedder-Policy"], path
      assert_equal "SAMEORIGIN", response.headers["X-Frame-Options"], path
    end
  end

  test "reading either starts no session, where forged requests are refused as they are in production" do
    with_forgery_protection do
      [ town_path, player_path ].each do |path|
        get path
        assert_response :success, path
        assert_nil response.headers["Set-Cookie"], path
      end

      with_early_access do
        let_in_by_early_access

        [ town_path, player_path ].each do |path|
          get path
          assert_response :success, path
          assert_nil response.headers["Set-Cookie"], path
        end
      end
    end
  end

  test "an owner-only site keeps both behind the code and the sign-in" do
    with_owner_only do
      [ town_path, player_path ].each do |path|
        get path
        assert_redirected_to new_session_path, path
      end

      with_early_access do
        get town_path
        assert_redirected_to new_early_access_path
      end
    end
  end

  test "an address written another way is sent to the page's own, where the town finds its player beside it" do
    get "/town/"
    assert_redirected_to town_path

    get "/town/?frame&play"
    assert_redirected_to "/town?frame&play"

    get town_path, env: { "PATH_INFO" => "//town" }
    assert_redirected_to town_path

    get "/player.html/"
    assert_redirected_to player_path

    get "/town?frame&play"
    assert_response :success
  end

  test "neither has another address" do
    [ "/town.html", "/player", "/player.json", "/demo.html" ].each do |path|
      get path
      assert_response :not_found, path
    end
  end

  private
    # As production is set: the test environment turns the check for forged requests off.
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
