require "test_helper"

class EarlyAccessesControllerTest < ActionDispatch::IntegrationTest
  PASSWORD = "let me in"

  setup { @user = users(:owner) }

  test "nothing is asked unless the environment sets a password" do
    assert_nil Rails.configuration.x.early_access_password

    get root_path
    assert_response :success

    get new_early_access_path
    assert_redirected_to root_url
  end

  test "with a password set, every page leads to the one that asks for it, the front door among them" do
    with_early_access do
      [ root_path, welcome_path, radio_path, public_pieces_path, public_piece_path("a-piece"), town_path, player_path,
        screen_path, download_path, invite_requests_path, arrangements_path ].each do |path|
        get path
        assert_redirected_to new_early_access_path, path
      end

      follow_redirect!
      assert_response :success
      assert_equal "auth/early-access", inertia_props["component"]
    end
  end

  # All a browser that has not been let in is shown of the site: a field for the password and
  # the way to sign in. The landing page's head, which says what the instrument is and has a
  # picture of it, is behind the password with the page.
  test "the page that asks for it says nothing of what the instrument is" do
    with_early_access do
      get new_early_access_path

      assert_equal({ "errors" => {} }, inertia_props["props"])
      assert_select "title", "Ambient Town"
      assert_select "meta[name=description]", count: 0
      assert_select "meta[property^='og:']", count: 0
      assert_select "link[rel=canonical]", count: 0
    end
  end

  # The page is the instrument's own, script and all. The landing page and the Square are
  # for any browser, and behind the password that is any browser that could give it.
  test "a browser too old for the instrument is told so at the page that asks for the password, whichever page it asked for" do
    with_early_access do
      TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
        [ root_path, welcome_path, public_pieces_path, radio_path ].each do |path|
          get path, headers: { "User-Agent" => user_agent }
          assert_redirected_to new_early_access_path, "#{name} at #{path}"
        end

        get new_early_access_path, headers: { "User-Agent" => user_agent }
        assert_response :not_acceptable, name
      end
    end
  end

  test "what a person with no password uses instead stands in front of it: the sign-in, an invitation, the Mac app's own sign-in" do
    with_early_access do
      [ new_session_path, join_path ].each do |path|
        get path
        assert_response :success, path
      end

      post device_path, params: { email_address: @user.email_address, password: "password" }, as: :json
      assert_response :created

      get desktop_update_path(platform: "darwin", arch: "arm64", built_at: Time.utc(2026, 10, 1).iso8601)
      assert_response :no_content
    end
  end

  test "signing in is not behind it: an account says more than the password does, and is let in by it" do
    with_early_access do
      get new_session_path
      assert_response :success

      post session_path, params: { email_address: @user.email_address, password: "password" }
      assert_redirected_to root_url
      assert cookies[:session_id].present?

      get download_path
      assert_response :success
    end
  end

  test "a browser that is signed in is let in when the password has changed since it was" do
    with_early_access("an earlier one") { post early_access_path, params: { password: "an earlier one" } }
    sign_in_as(@user)

    with_early_access do
      get root_path
      assert_equal "live/index", inertia_props["component"]
      assert_equal @user.email_address, inertia_props["props"]["account"]["email"]

      get arrangements_path, as: :json
      assert_response :success
    end
  end

  test "a sign-in that has ended lets nobody in: the front door asks for the password again, and a fetch is told so" do
    sign_in_as(@user)
    Current.session.destroy!

    with_early_access do
      get root_path
      assert_redirected_to new_early_access_path

      get arrangements_path, as: :json
      assert_response :forbidden
      assert_equal EarlyAccessGate::LOCKED, response.parsed_body["error"]
    end
  end

  test "a fetch is told in words instead of being redirected" do
    with_early_access do
      get arrangements_path, as: :json
      assert_response :forbidden
      assert_equal EarlyAccessGate::LOCKED, response.parsed_body["error"]
      assert_match "/session/new", response.parsed_body["error"]

      post agent_turns_path, params: { messages: [] }, as: :json
      assert_response :forbidden
    end
  end

  test "the health check answers without it" do
    with_early_access do
      get rails_health_check_path
      assert_response :success
    end
  end

  test "the password unlocks the instrument and the pages behind it" do
    with_early_access do
      post early_access_path, params: { password: PASSWORD }

      assert_redirected_to root_url
      follow_redirect!
      assert_response :success

      get download_path
      assert_response :success
    end
  end

  test "the password leads back to the download page for someone who asked for it, and only then" do
    with_early_access do
      get download_path
      assert_redirected_to new_early_access_path

      post early_access_path, params: { password: PASSWORD }
      assert_redirected_to download_url

      post early_access_path, params: { password: PASSWORD }
      assert_redirected_to root_url
    end
  end

  test "the last page asked for decides where the password leads" do
    with_early_access do
      get download_path
      get invite_requests_path
      assert_redirected_to new_early_access_path

      post early_access_path, params: { password: PASSWORD }
      assert_redirected_to root_url
    end
  end

  # A link someone was sent leads where it said it would, once they have given the password.
  test "the password leads back to the page that was asked for: the landing page, the radio, the Square, a piece, the town" do
    [ welcome_url, radio_url, public_pieces_url, public_pieces_page_url(2), public_piece_url("a-piece"),
      town_url, "#{town_url}?frame&play", player_url ].each do |address|
      with_early_access do
        get address
        assert_redirected_to new_early_access_path, address

        post early_access_path, params: { password: PASSWORD }
        assert_redirected_to address
      end
      reset!
    end
  end

  test "a file has no page at its address to come back to: asked for last, it leaves the password to open the instrument" do
    with_early_access do
      get public_piece_url("a-piece")
      get public_piece_audio_path("a-piece")
      assert_redirected_to new_early_access_path

      post early_access_path, params: { password: PASSWORD }
      assert_redirected_to root_url
    end
  end

  # The page that asks for it is the instrument's, and gives it through Inertia, which would
  # swap the next page in. Not every page is one it has: the Square, the radio and the landing
  # page have a script and a stylesheet of their own, and the town is no page of Inertia's.
  test "given through Inertia, the password has the page it leads to loaded whole" do
    with_early_access do
      get public_pieces_url

      post early_access_path, params: { password: PASSWORD, link: true }, headers: { "X-Inertia" => "true" }, as: :json
      assert_response :conflict
      assert_equal public_pieces_url, response.headers["X-Inertia-Location"]
      assert cookies[:early_access].present?

      post early_access_path, params: { password: PASSWORD }, headers: { "X-Inertia" => "true" }
      assert_response :conflict
      assert_equal root_url, response.headers["X-Inertia-Location"]

      post early_access_path, params: { password: "let me out" }, headers: { "X-Inertia" => "true" }
      assert_redirected_to new_early_access_path
    end
  end

  test "a wrong password leaves it locked and says so" do
    with_early_access do
      post early_access_path, params: { password: "let me out" }
      assert_redirected_to new_early_access_path
      assert_not cookies[:early_access].present?

      follow_redirect!
      assert_equal EarlyAccessesController::WRONG, inertia_props["props"]["errors"]["password"]

      get download_path
      assert_redirected_to new_early_access_path
    end
  end

  test "an unlocked browser is not asked again, and skips the page" do
    with_early_access do
      post early_access_path, params: { password: PASSWORD }

      get new_early_access_path
      assert_redirected_to root_url
    end
  end

  test "a new password asks everyone again" do
    with_early_access { post early_access_path, params: { password: PASSWORD } }

    with_early_access("another one") do
      get download_path
      assert_redirected_to new_early_access_path
    end
  end

  test "it is not an account: what the server keeps still needs the owner" do
    with_early_access do
      post early_access_path, params: { password: PASSWORD }

      get root_path
      assert_nil inertia_props["props"]["account"]

      get arrangements_path, as: :json
      assert_response :unauthorized

      sign_in_as(@user)
      get arrangements_path, as: :json
      assert_response :success
    end
  end

  test "an owner-only site asks for the password first and the sign-in second" do
    with_early_access do
      with_owner_only do
        get root_path
        assert_redirected_to new_early_access_path

        post early_access_path, params: { password: PASSWORD }
        assert_redirected_to root_url

        follow_redirect!
        assert_redirected_to new_session_path
      end
    end
  end

  test "an owner-only site asks its owner for the password too: being signed in does not stand in for it there" do
    sign_in_as(User.owner)

    with_early_access do
      with_owner_only do
        get root_path
        assert_redirected_to new_early_access_path

        get arrangements_path, as: :json
        assert_response :forbidden
      end
    end
  end

  test "the front door is a page asked for too: the password given from it opens the instrument" do
    with_early_access do
      get download_path
      get root_path
      assert_redirected_to new_early_access_path

      post early_access_path, params: { password: PASSWORD }
      assert_redirected_to root_url

      follow_redirect!
      assert_equal "live/index", inertia_props["component"]
    end
  end

  # The landing page had a field for the password while it stood in front of early access,
  # and said so with what it sent. A page of it left open since then is answered as the page
  # that asks for it is.
  test "what a landing page from before it was put behind the password sends is taken as any other try" do
    with_early_access do
      post early_access_path, params: { password: "let me out", from: "welcome" }
      assert_redirected_to new_early_access_path
      assert_not cookies[:early_access].present?

      follow_redirect!
      assert_equal EarlyAccessesController::WRONG, inertia_props["props"]["errors"]["password"]

      get new_early_access_path
      assert_nil inertia_props["props"]["errors"]["password"], "it is said once"

      post early_access_path, params: { password: PASSWORD, from: "welcome" }
      assert_redirected_to root_url
    end
  end

  test "it is asked of a browser that has nothing of this site's yet, so no token is asked for where forged requests are refused" do
    with_early_access do
      with_forgery_protection do
        post early_access_path, params: { password: PASSWORD }
        assert_redirected_to root_url
        assert cookies[:early_access].present?
      end
    end
  end

  test "it is taken from this site's own pages: another site's form is refused, before a try is counted" do
    with_early_access do
      with_forgery_protection do
        post early_access_path, params: { password: PASSWORD }, headers: { "Origin" => "https://elsewhere.example" }
        assert_response :forbidden
        assert_not cookies[:early_access].present?

        post early_access_path, params: { password: PASSWORD }, headers: { "Origin" => "null" }
        assert_response :forbidden

        post early_access_path, params: { password: PASSWORD }, headers: { "Origin" => "http://www.example.com" }
        assert_redirected_to root_url
        assert cookies[:early_access].present?
      end
    end

    # The tries are counted by a filter of their own, which has no name: it is the one after.
    filters = EarlyAccessesController._process_action_callbacks.select { |callback| callback.kind == :before }.map(&:filter)
    assert_operator filters.index(:require_this_site), :<, filters.rindex { |filter| filter.is_a?(Proc) }
  end

  test "an invite link's password is given by the page with no press: it opens what the form's would" do
    with_early_access do
      post early_access_path, params: { password: PASSWORD, link: true }, as: :json
      assert_redirected_to root_url
      assert cookies[:early_access].present?

      follow_redirect!
      assert_equal "live/index", inertia_props["component"]
    end
  end

  test "an invite link to the download page opens that page, as the typed password does for someone sent there" do
    with_early_access do
      get download_path
      assert_redirected_to new_early_access_path

      post early_access_path, params: { password: PASSWORD, link: true }, as: :json
      assert_redirected_to download_url
    end
  end

  test "a link's password that is wrong comes back to the page that sent it, and says so" do
    with_early_access do
      post early_access_path, params: { password: "let me out", link: true }, as: :json
      assert_redirected_to new_early_access_path
      assert_not cookies[:early_access].present?

      follow_redirect!
      assert_equal "auth/early-access", inertia_props["component"]
      assert_equal EarlyAccessesController::WRONG, inertia_props["props"]["errors"]["password"]
    end
  end

  # The link is the site's address with the password after a #, which no browser sends: the
  # front door sends the browser on, the # goes with it, and the page that asks gives it.
  test "an invite link to the front door is sent on to the page that gives its password, and that opens the instrument" do
    with_early_access do
      get root_path
      assert_redirected_to new_early_access_path
      assert_nil URI(response.location).fragment, "an address that named a part of its own would take the link's place"

      post early_access_path, params: { password: PASSWORD, link: true }, as: :json
      assert_redirected_to root_url

      follow_redirect!
      assert_equal "live/index", inertia_props["component"]
    end
  end

  test "an invite link to a piece on the Square opens that piece" do
    with_early_access do
      get public_piece_path("a-piece")
      assert_redirected_to new_early_access_path

      post early_access_path, params: { password: PASSWORD, link: true }, headers: { "X-Inertia" => "true" }, as: :json
      assert_equal public_piece_url("a-piece"), response.headers["X-Inertia-Location"]
    end
  end

  test "ten tries are taken in three minutes, right or wrong, and the next is refused where it was made" do
    with_early_access do
      with_attempts_counted do
        10.times { post early_access_path, params: { password: "let me out" } }
        assert_redirected_to new_early_access_path
        follow_redirect!
        assert_equal EarlyAccessesController::WRONG, inertia_props["props"]["errors"]["password"]

        post early_access_path, params: { password: PASSWORD }
        assert_redirected_to new_early_access_path
        assert_not cookies[:early_access].present?
        follow_redirect!
        assert_equal EarlyAccessesController::TOO_MANY, inertia_props["props"]["errors"]["password"]
      end
    end
  end

  test "a link's tries are counted apart: a link spends none of the tries a visitor types, and has ten of its own" do
    with_early_access do
      with_attempts_counted do
        10.times { post early_access_path, params: { password: "let me out", link: true }, as: :json }
        follow_redirect!
        assert_equal EarlyAccessesController::WRONG, inertia_props["props"]["errors"]["password"]

        post early_access_path, params: { password: PASSWORD, link: true }, as: :json
        assert_redirected_to new_early_access_path
        assert_not cookies[:early_access].present?, "the eleventh try of a link is refused, right as it is"
        follow_redirect!
        assert_equal EarlyAccessesController::TOO_MANY, inertia_props["props"]["errors"]["password"]

        9.times { post early_access_path, params: { password: "let me out" } }
        post early_access_path, params: { password: PASSWORD }
        assert_redirected_to root_url
        assert cookies[:early_access].present?, "the visitor still has the ten they type"
      end
    end
  end

  test "what a try says of itself picks one of the two counts and makes no third: twenty tries are all there are" do
    with_early_access do
      with_attempts_counted do
        10.times { post early_access_path, params: { password: "let me out" } }
        10.times { post early_access_path, params: { password: "let me out", link: "1" } }

        [ {}, { link: "1" }, { link: "anything else" }, { link: true } ].each do |said|
          post early_access_path, params: { password: PASSWORD, **said }
          assert_redirected_to new_early_access_path
          assert_not cookies[:early_access].present?
        end
      end
    end
  end

  private
    # The test environment's cache keeps nothing, so there the tries are not counted. The
    # limiter holds the store it was given when the controller was read, so that store is the
    # one to count: for as long as the block runs it counts in a store that keeps what it is
    # given (as in JoinsControllerTest).
    def with_attempts_counted
      counting = ActiveSupport::Cache::MemoryStore.new
      held = EarlyAccessesController.cache_store
      held.define_singleton_method(:increment) { |*arguments, **options| counting.increment(*arguments, **options) }
      yield
    ensure
      held.singleton_class.send(:remove_method, :increment)
    end

    # As production is set: the test environment turns the check for forged requests off.
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
