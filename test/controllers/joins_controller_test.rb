require "test_helper"

class JoinsControllerTest < ActionDispatch::IntegrationTest
  DEAD = "This invitation is no longer good. Ask whoever sent it for another. If you have an account already, sign in."

  setup do
    @invitation = AccountInvitation.make("friend@example.com")
    @token = @invitation.token
  end

  test "the page opens for a browser that has neither the site's code nor a sign-in" do
    with_early_access do
      get join_path

      assert_response :success
      assert_equal "auth/join", inertia_props["component"]
      assert_nil inertia_props["props"]["closed"]
      assert_not cookies[:early_access].present?
    end
  end

  test "the page opens for a browser too old for the instrument, and for what reads a link to preview it" do
    TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
      get join_path, headers: { "User-Agent" => user_agent }

      assert_response :success, name
      assert_equal "auth/join", inertia_props["component"], name
    end
  end

  test "a live invitation's token is answered with the address it is for, and looking uses nothing up" do
    with_early_access do
      2.times do
        post invitation_join_path, params: { token: @token }, as: :json

        assert_response :success
        assert_equal({ "email_address" => "friend@example.com", "signed_in_as_other" => false }, response.parsed_body)
      end
    end
  end

  test "a lookup from a browser that is signed in says that it is" do
    sign_in_as users(:other)

    post invitation_join_path, params: { token: @token }, as: :json

    assert_response :success
    assert_equal({ "email_address" => "friend@example.com", "signed_in_as_other" => true }, response.parsed_body)
  end

  test "every dead invitation is answered alike: used, expired, cancelled, never made, and none given" do
    used = AccountInvitation.make("used@example.com")
    used_token = used.token
    used.accept(name: "Used", password: "a long password")
    expired = AccountInvitation.make("expired@example.com")
    expired.update_columns(expires_at: 1.minute.ago)
    cancelled = AccountInvitation.make("cancelled@example.com")
    cancelled.destroy!

    answers = [ { token: used_token }, { token: expired.token }, { token: cancelled.token }, { token: "never-made" }, { token: "" }, {} ].map do |given|
      post invitation_join_path, params: given, as: :json
      [ response.status, response.parsed_body ]
    end

    assert_equal [ [ 404, { "error" => DEAD } ] ], answers.uniq
  end

  test "accepting makes the account, signs the browser in and opens the instrument" do
    assert_difference -> { User.count }, +1 do
      post join_path, params: { token: @token, name: " Friend ", password: "a long password" }
    end

    assert_redirected_to root_url
    friend = User.find_by!(email_address: "friend@example.com")
    assert_equal "Friend", friend.name
    assert friend.authenticate("a long password")
    assert_equal "accepted", @invitation.reload.state
    # No site password is set here: there is no pass to hand out, and making one would raise.
    assert_not cookies[:early_access].present?

    follow_redirect!
    assert_equal "live/index", inertia_props["component"]
    assert_equal({ "email" => "friend@example.com", "name" => "Friend", "id" => friend.public_id, "invites" => false }, inertia_props["props"]["account"])
  end

  test "accepting lets the browser past early access, with a pass that stands once the sign-in has ended" do
    with_early_access do
      post join_path, params: { token: @token, name: "Friend", password: "a long password" }
      assert_redirected_to root_url

      follow_redirect!
      assert_equal "live/index", inertia_props["component"]

      delete session_path, as: :json
      assert_response :no_content

      get download_path
      assert_response :success
    end
  end

  test "the page's own acceptance is answered with a fresh load of the instrument, not one swapped into the page" do
    post join_path, params: { token: @token, name: "Friend", password: "a long password" }, headers: { "X-Inertia" => "true" }, as: :json

    assert_response :conflict
    assert_equal root_url, response.headers["X-Inertia-Location"]
    assert cookies[:session_id].present?
    assert_equal "friend@example.com", Session.sole.user.email_address
  end

  test "accepting in a browser that is signed in as someone else ends that sign-in there" do
    sign_in_as users(:other)
    theirs = users(:other).sessions.sole

    post join_path, params: { token: @token, name: "Friend", password: "a long password" }

    assert_redirected_to root_url
    assert_not Session.exists?(theirs.id)
    assert_equal "friend@example.com", Session.sole.user.email_address

    follow_redirect!
    assert_equal "friend@example.com", inertia_props["props"]["account"]["email"]
  end

  test "accepting starts the browser afresh: a forgery token from before it is good for nothing after" do
    sign_in_as users(:other)

    with_forgery_protection do
      get join_path
      before = forgery_token

      post invitation_join_path, params: { token: @token }, headers: { "X-CSRF-Token" => before }, as: :json
      assert_response :success

      post join_path, params: { token: @token, name: "Friend", password: "a long password" }, headers: { "X-CSRF-Token" => before }
      assert_redirected_to root_url

      patch account_path, params: { name: "Renamed" }, headers: { "X-CSRF-Token" => before }, as: :json
      assert_response :unprocessable_entity
      assert_equal "This page is out of date. Reload it and try again.", response.parsed_body["error"]

      get root_path
      patch account_path, params: { name: "Renamed" }, headers: { "X-CSRF-Token" => forgery_token }, as: :json
      assert_response :success
      assert_equal "Renamed", User.find_by!(email_address: "friend@example.com").name
    end
  end

  test "with the forgery check on, a request that is not the page's own is refused: no account is made, and whoever is signed in stays so" do
    sign_in_as users(:other)

    with_forgery_protection do
      post invitation_join_path, params: { token: @token }, as: :json
      assert_response :unprocessable_entity

      assert_no_difference -> { User.count } do
        post join_path, params: { token: @token, name: "Friend", password: "a long password" }
      end
      assert_response :unprocessable_entity
    end

    assert_equal @invitation, AccountInvitation.live(@token)
    assert_equal users(:other), Session.sole.user

    get root_path
    assert_equal "other@example.com", inertia_props["props"]["account"]["email"]
  end

  test "a refused name or password is said on the page, makes no account and leaves the invitation to be accepted" do
    assert_no_difference -> { User.count } do
      post join_path, params: { token: @token, name: " ", password: "too short" }
    end

    assert_redirected_to join_path
    assert_not cookies[:session_id].present?
    follow_redirect!
    assert_equal({ "name" => "A name is 1 to 40 characters.", "password" => "A password is 10 characters or more, and 72 bytes at most." }, inertia_props["props"]["errors"])

    post join_path, params: { token: @token, name: "Friend", password: "a long password" }
    assert_redirected_to root_url
    assert User.exists?(email_address: "friend@example.com")
  end

  # The page's form sends text. A request that is not the page's can send anything.
  test "a name or a password that is not text is refused as one left out, not an error of the server's" do
    assert_no_difference -> { User.count } do
      post join_path, params: { token: @token, name: [ "Friend" ], password: 5 }, as: :json
    end

    assert_redirected_to join_path
    follow_redirect!
    assert_equal %w[ name password ], inertia_props["props"]["errors"].keys.sort
  end

  test "accepting a dead invitation makes no account and says the one sentence" do
    used = AccountInvitation.make("used@example.com")
    used_token = used.token
    used.accept(name: "Used", password: "a long password")

    [ { token: used_token }, { token: "never-made" }, {} ].each do |given|
      assert_no_difference -> { User.count } do
        post join_path, params: { name: "Friend", password: "a long password", **given }
      end

      assert_redirected_to join_path
      assert_not cookies[:session_id].present?
      follow_redirect!
      assert_equal({ "token" => DEAD }, inertia_props["props"]["errors"])
    end
  end

  test "where the site is its owner's alone, the page, the lookup and the acceptance all say the one sentence, and no account is made" do
    with_early_access do
      with_owner_only do
        get join_path
        assert_response :success
        assert_equal DEAD, inertia_props["props"]["closed"]

        post invitation_join_path, params: { token: @token }, as: :json
        assert_response :not_found
        assert_equal({ "error" => DEAD }, response.parsed_body)

        assert_no_difference -> { User.count } do
          post join_path, params: { token: @token, name: "Friend", password: "a long password" }
        end
        assert_redirected_to join_path
        assert_not cookies[:session_id].present?
        follow_redirect!
        assert_equal({ "token" => DEAD }, inertia_props["props"]["errors"])
      end
    end

    assert_equal @invitation, AccountInvitation.live(@token)
  end

  test "an eleventh lookup, and an eleventh acceptance, within three minutes is turned away in words, and the acceptance leaves the invitation to be accepted" do
    with_attempts_counted do
      10.times do
        post invitation_join_path, params: { token: @token }, as: :json
        assert_response :success
      end
      post invitation_join_path, params: { token: @token }, as: :json
      assert_response :too_many_requests
      assert_equal({ "error" => "Too many attempts. Try again later." }, response.parsed_body)

      # Counted apart: the lookups took none of the acceptances.
      10.times do
        post join_path, params: { token: @token, name: " ", password: "too short" }
        assert_redirected_to join_path
        follow_redirect!
        assert_equal %w[ name password ], inertia_props["props"]["errors"].keys.sort
      end
      assert_no_difference -> { User.count } do
        post join_path, params: { token: @token, name: "Friend", password: "a long password" }
      end
      assert_redirected_to join_path
      assert_not cookies[:session_id].present?
      follow_redirect!
      assert_equal({ "password" => "Too many attempts. Try again later." }, inertia_props["props"]["errors"])
    end

    assert_equal @invitation, AccountInvitation.live(@token)
    post join_path, params: { token: @token, name: "Friend", password: "a long password" }
    assert_redirected_to root_url
  end

  private
    # The test environment's cache keeps nothing, so there no limiter counts. Each limiter
    # holds the store it was given when its controller was read, so that store is the one
    # to count: for as long as the block runs it counts in a store that keeps what it is given.
    def with_attempts_counted
      counting = ActiveSupport::Cache::MemoryStore.new
      held = JoinsController.cache_store
      held.define_singleton_method(:increment) { |*arguments, **options| counting.increment(*arguments, **options) }
      yield
    ensure
      held.singleton_class.send(:remove_method, :increment)
    end

    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end

    # The token the page that was just fetched would send back.
    def forgery_token
      css_select("meta[name='csrf-token']").sole["content"]
    end
end
