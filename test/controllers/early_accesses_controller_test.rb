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

  test "with a password set, every page behind the front door leads to the one that asks for it" do
    with_early_access do
      get download_path
      assert_redirected_to new_early_access_path

      get invite_requests_path
      assert_redirected_to new_early_access_path

      follow_redirect!
      assert_response :success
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

  test "a sign-in that has ended lets nobody in: the front door is the landing page again, and a fetch is told so" do
    sign_in_as(@user)
    Current.session.destroy!

    with_early_access do
      get root_path
      assert_equal "welcome/show", inertia_props["component"]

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
      assert_response :success

      post early_access_path, params: { password: PASSWORD }
      assert_redirected_to root_url
    end
  end

  test "the landing page asks for it too: given there it opens the instrument" do
    with_early_access do
      get root_path
      assert_equal "welcome/show", inertia_props["component"]

      post early_access_path, params: { password: PASSWORD, from: EarlyAccessesController::LANDING_PAGE }
      assert_redirected_to root_url

      follow_redirect!
      assert_equal "live/index", inertia_props["component"]
    end
  end

  test "a wrong one given on the landing page comes back to its field there and says so" do
    with_early_access do
      post early_access_path, params: { password: "let me out", from: EarlyAccessesController::LANDING_PAGE }
      assert_redirected_to root_url(anchor: "code")
      assert_not cookies[:early_access].present?

      follow_redirect!
      assert_equal "welcome/show", inertia_props["component"]
      assert_equal false, inertia_props["props"]["inside"]
      assert_equal EarlyAccessesController::WRONG, inertia_props["props"]["errors"]["password"]

      get root_path
      assert_nil inertia_props["props"]["errors"]["password"], "it is said once"
    end
  end

  test "the landing page has no token to send, so none is asked for where forged requests are refused" do
    with_early_access do
      with_forgery_protection do
        get root_path
        assert_response :success

        post early_access_path, params: { password: PASSWORD, from: EarlyAccessesController::LANDING_PAGE }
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
      post early_access_path, params: { password: PASSWORD, link: true, from: EarlyAccessesController::LANDING_PAGE }, as: :json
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
      post early_access_path, params: { password: "let me out", link: true, from: EarlyAccessesController::LANDING_PAGE }, as: :json
      assert_redirected_to root_url(anchor: "code")
      assert_not cookies[:early_access].present?

      follow_redirect!
      assert_equal "welcome/show", inertia_props["component"]
      assert_equal EarlyAccessesController::WRONG, inertia_props["props"]["errors"]["password"]

      post early_access_path, params: { password: "let me out", link: true }, as: :json
      assert_redirected_to new_early_access_path
    end
  end

  test "ten tries are taken in three minutes, right or wrong, and the next is refused where it was made" do
    with_early_access do
      with_attempts_counted do
        10.times { post early_access_path, params: { password: "let me out" } }
        assert_redirected_to new_early_access_path
        follow_redirect!
        assert_equal EarlyAccessesController::WRONG, inertia_props["props"]["errors"]["password"]

        post early_access_path, params: { password: PASSWORD, from: EarlyAccessesController::LANDING_PAGE }
        assert_redirected_to root_url(anchor: "code")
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
