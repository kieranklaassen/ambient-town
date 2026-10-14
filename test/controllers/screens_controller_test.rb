require "test_helper"

# The picture of a piece in a window of its own: a page of the static build (standalone/),
# served by the site where the instrument opens it.
class ScreensControllerTest < ActionDispatch::IntegrationTest
  PASSWORD = "let me in"

  test "the screen is the static build's page, with the script the site's own build made of it" do
    get screen_path

    assert_response :success
    assert_equal "text/html; charset=utf-8", response.headers["Content-Type"]
    assert_select "title", "Ambient Town visuals"
    assert_select "canvas#picture"
    assert_select "script[src$='.ts']", count: 0
    assert_select "script[type=module]" do |scripts|
      assert_match %r{\A/vite-test/assets/screen-.+\.js\z}, scripts.sole["src"]
    end
  end

  test "it stands at the root of the site, where the instrument asks for it from any of its pages" do
    assert_equal "/screen.html", screen_path
  end

  test "on the site it is set in the app's own typeface" do
    get screen_path

    assert_select "link[rel=stylesheet]" do |sheets|
      sheet = Rails.public_path.join(sheets.sole["href"].delete_prefix("/")).read
      assert_match(/font-family:\s*["']?Jost Variable/, sheet)
    end
  end

  test "a stranger is not given it: it is behind early access, as the instrument is" do
    with_early_access do
      get screen_path
      assert_redirected_to new_early_access_path

      post early_access_path, params: { password: PASSWORD }
      assert_redirected_to screen_url

      follow_redirect!
      assert_response :success
    end
  end

  test "a browser that has been let in is given it" do
    with_early_access do
      let_in_by_early_access

      get screen_path
      assert_response :success
    end
  end

  test "it is isolated as the instrument is, so the two are let speak to each other" do
    get screen_path

    assert_equal "same-origin", response.headers["Cross-Origin-Opener-Policy"]
    assert_equal "credentialless", response.headers["Cross-Origin-Embedder-Policy"]
    assert_equal "SAMEORIGIN", response.headers["X-Frame-Options"]
  end

  test "reading it starts no session, where forged requests are refused as they are in production" do
    with_forgery_protection do
      get screen_path
      assert_response :success
      assert_nil response.headers["Set-Cookie"]

      with_early_access do
        let_in_by_early_access

        get screen_path
        assert_response :success
        assert_nil response.headers["Set-Cookie"]
      end
    end
  end

  test "an owner-only site keeps it behind the code and the sign-in" do
    with_owner_only do
      get screen_path
      assert_redirected_to new_session_path

      with_early_access do
        get screen_path
        assert_redirected_to new_early_access_path
      end
    end
  end

  test "an address written another way is sent to the page's own" do
    get "/screen.html/"
    assert_redirected_to screen_path
  end

  test "it has no other address" do
    [ "/screen", "/screen.json", "/screens" ].each do |path|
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
