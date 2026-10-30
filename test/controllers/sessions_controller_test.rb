require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  NO_OTHER_ACCOUNT = "This site is set to be its owner's alone, so no other account signs in here."

  setup { @user = users(:owner) }

  test "new renders the login page" do
    get new_session_path
    assert_response :success
  end

  test "create with valid credentials signs in and redirects to root" do
    post session_path, params: { email_address: @user.email_address, password: "password" }

    assert_redirected_to root_url
    assert cookies[:session_id].present?
    # No site password is set here: there is no pass to hand out, and making one would raise.
    assert_not cookies[:early_access].present?

    follow_redirect!
    assert_response :success
  end

  test "create with invalid credentials re-renders login with an error and no session" do
    post session_path, params: { email_address: @user.email_address, password: "wrong" }

    assert_redirected_to new_session_path
    assert_not cookies[:session_id].present?
  end

  test "create from the page answers with the account and keeps the page where it is" do
    post session_path, params: { email_address: @user.email_address, password: "password" }, as: :json

    assert_response :created
    assert_equal({ "account" => { "email" => @user.email_address, "name" => "Sam", "id" => @user.public_id, "invites" => false } }, response.parsed_body)
    assert cookies[:session_id].present?
  end

  test "create from the page says what was wrong instead of redirecting" do
    post session_path, params: { email_address: @user.email_address, password: "wrong" }, as: :json

    assert_response :unauthorized
    assert_equal "Try another email address or password.", response.parsed_body["error"]
    assert_not cookies[:session_id].present?
  end

  test "create with an email address or a password left out is a wrong sign-in, not an error of the server's" do
    [ {}, { email_address: @user.email_address }, { password: "password" } ].each do |given|
      post session_path, params: given
      assert_redirected_to new_session_path

      post session_path, params: given, as: :json
      assert_response :unauthorized
      assert_equal "Try another email address or password.", response.parsed_body["error"]
      assert_not cookies[:session_id].present?
    end
  end

  # A page's form sends text. A request that is not the page's can send anything.
  test "create with a password or an email address that is not text is a wrong sign-in, not an error of the server's" do
    [
      { email_address: @user.email_address, password: 5 },
      { email_address: @user.email_address, password: true },
      { email_address: "nobody@example.com", password: 5 },
      { email_address: 5, password: "password" },
      { email_address: @user.email_address, password: "password\u0000" },
      { email_address: "#{@user.email_address}\u0000", password: "pass\u0000word" }
    ].each do |given|
      post session_path, params: given, as: :json

      assert_response :unauthorized, "expected #{given} to be a wrong sign-in"
      assert_equal "Try another email address or password.", response.parsed_body["error"]
      assert_not cookies[:session_id].present?
    end

    post session_path, params: { email_address: @user.email_address, password: fixture_file_upload("not_audio.txt", "text/plain") }
    assert_redirected_to new_session_path
  end

  test "with the site in early access, the login page opens and an account signs in without the site's code" do
    with_early_access do
      get new_session_path
      assert_response :success
      assert_equal "auth/login", inertia_props["component"]

      post session_path, params: { email_address: @user.email_address, password: "password" }
      assert_redirected_to root_url
      assert cookies[:session_id].present?

      follow_redirect!
      assert_equal "live/index", inertia_props["component"]
      assert_equal @user.email_address, inertia_props["props"]["account"]["email"]
    end
  end

  test "a sign-in lets the browser past early access, with a pass that stands once the sign-in has ended" do
    with_early_access do
      post session_path, params: { email_address: @user.email_address, password: "password" }, as: :json
      assert_response :created

      delete session_path, as: :json
      assert_response :no_content

      get download_path
      assert_response :success
    end
  end

  test "with the site in early access, a wrong password is still refused, and lets the browser past nothing" do
    with_early_access do
      post session_path, params: { email_address: @user.email_address, password: "wrong" }
      assert_redirected_to new_session_path
      assert_not cookies[:session_id].present?
      assert_not cookies[:early_access].present?

      post session_path, params: { email_address: @user.email_address, password: "wrong" }, as: :json
      assert_response :unauthorized
      assert_equal "Try another email address or password.", response.parsed_body["error"]

      get download_path
      assert_redirected_to new_early_access_path
    end
  end

  test "where the site is its owner's alone, the login page and the sign-in stay behind the site's code" do
    with_early_access do
      with_owner_only do
        get new_session_path
        assert_redirected_to new_early_access_path

        post session_path, params: { email_address: @user.email_address, password: "password" }
        assert_redirected_to new_early_access_path
        assert_not cookies[:session_id].present?
      end
    end
  end

  test "where the site is its owner's alone, only its owner signs in, and another account is told so" do
    User.owner.update!(password: "the owner's own")

    with_owner_only do
      post session_path, params: { email_address: @user.email_address, password: "password" }
      assert_redirected_to new_session_path
      assert_not cookies[:session_id].present?
      follow_redirect!
      assert_equal NO_OTHER_ACCOUNT, inertia_props["props"]["errors"]["email_address"]

      post session_path, params: { email_address: @user.email_address, password: "password" }, as: :json
      assert_response :forbidden
      assert_equal NO_OTHER_ACCOUNT, response.parsed_body["error"]
      assert_not cookies[:session_id].present?
      assert_equal 0, Session.count

      post session_path, params: { email_address: User::OWNER_EMAIL, password: "the owner's own" }
      assert_redirected_to root_url
      follow_redirect!
      assert_equal User::OWNER_EMAIL, inertia_props["props"]["account"]["email"]
    end
  end

  test "where the site is its owner's alone, another account's sign-in does not resume, and is told so where it asks" do
    sign_in_as(@user)

    with_owner_only do
      get device_path, as: :json
      assert_response :unauthorized
      assert_equal NO_OTHER_ACCOUNT, response.parsed_body["error"]

      get root_path
      assert_redirected_to new_session_path
      follow_redirect!
      assert_equal NO_OTHER_ACCOUNT, inertia_props["props"]["errors"]["email_address"]
    end

    # It was left as it was, and is good again once the site is opened.
    get device_path, as: :json
    assert_response :success
    assert_equal @user.email_address, response.parsed_body["account"]["email"]
  end

  test "where the site is its owner's alone, a device signed in to another account is turned away, and not as one whose sign-in ended" do
    token = @user.sessions.create!.device_token

    with_owner_only do
      get device_path, headers: { "Authorization" => "Bearer #{token}" }
      assert_response :forbidden
      assert_equal NO_OTHER_ACCOUNT, response.parsed_body["error"]

      get root_path, headers: { "Authorization" => "Bearer #{token}" }
      assert_response :forbidden
      assert_equal NO_OTHER_ACCOUNT, response.parsed_body["error"]
    end

    # Its token was left as it was, and is good again once the site is opened.
    get device_path, headers: { "Authorization" => "Bearer #{token}" }
    assert_response :success
    assert_equal @user.email_address, response.parsed_body["account"]["email"]
  end

  test "where the site is its owner's alone, its owner's sign-in resumes" do
    sign_in_as(User.owner)

    with_owner_only do
      get device_path, as: :json
      assert_response :success
      assert_equal User::OWNER_EMAIL, response.parsed_body["account"]["email"]

      get root_path
      assert_response :success
      assert_equal User::OWNER_EMAIL, inertia_props["props"]["account"]["email"]
    end
  end

  test "destroy terminates the session and what needs one is gated again" do
    sign_in_as(@user)

    delete session_path
    assert_redirected_to new_session_path

    get arrangements_path
    assert_response :unauthorized
  end

  test "destroy from the page signs out without a redirect" do
    sign_in_as(@user)

    delete session_path, as: :json
    assert_response :no_content

    get root_path
    assert_nil inertia_props["props"]["account"]
  end

  test "destroy from the page where the sign-in has already ended is a sign-out all the same" do
    # Ended in another tab, or by a new password. A fetch follows a redirect with the DELETE it
    # sent, and the login page takes none: the page was told 404 and went on showing the account.
    delete session_path, as: :json
    assert_response :no_content

    # A page that was asked to sign out still ends at the login page.
    delete session_path
    assert_redirected_to new_session_path
  end

  test "signing in or out from the page with a forgery token that no longer stands says to reload, in words" do
    with_forgery_protection do
      assert_no_difference -> { Session.count } do
        post session_path, params: { email_address: @user.email_address, password: "password" }, as: :json
      end
      assert_response :unprocessable_entity
      assert_equal "This page is out of date. Reload it and try again.", response.parsed_body["error"]

      sign_in_as(@user)
      assert_no_difference -> { Session.count } do
        delete session_path, as: :json
      end
      assert_response :unprocessable_entity
      assert_equal "This page is out of date. Reload it and try again.", response.parsed_body["error"]

      # The login page's form is answered as it was.
      post session_path, params: { email_address: @user.email_address, password: "password" }
      assert_response :unprocessable_entity
      assert_equal "text/html", response.media_type
    end
  end

  test "signing in at the login page leads back to a page that was asked for, never to something that was sent" do
    # The page's own sign-out, from a tab whose sign-in was ended in another.
    delete session_path, as: :json
    post session_path, params: { email_address: @user.email_address, password: "password" }
    assert_redirected_to root_url

    sign_out
    # Where the site is its owner's alone, its owner is the one account that signs in.
    owner = User.owner
    owner.update!(password: "the owner's own")
    with_owner_only do
      get download_path
      assert_redirected_to new_session_path
      # Connect, pressed where the sign-in had ended: its form is posted into a tab of its own.
      post soundcloud_connection_path
      assert_redirected_to new_session_path

      post session_path, params: { email_address: owner.email_address, password: "the owner's own" }
      assert_redirected_to download_url
    end
  end

  test "auto-login is disabled unless the environment opts in" do
    assert_not Rails.configuration.x.auto_login.present?
  end

  test "auto-login signs an unauthenticated request in as the owner" do
    with_auto_login do
      assert_difference -> { User.count }, +1 do
        get root_path
      end

      assert_response :success
      assert cookies[:session_id].present?
      assert_equal User::OWNER_EMAIL, Session.sole.user.email_address
    end
  end

  test "auto-login reuses the existing owner account" do
    User.owner

    with_auto_login do
      assert_no_difference -> { User.count } do
        get root_path
      end

      assert_response :success
    end
  end

  test "auto-login replaces a stale session cookie instead of failing" do
    sign_in_as(@user)
    Current.session.destroy!

    with_auto_login do
      get root_path
      assert_response :success
    end
  end

  test "auto-login redirects the login page to root rather than trapping the user" do
    with_auto_login do
      get new_session_path
      assert_redirected_to root_url

      follow_redirect!
      assert_response :success
    end
  end

  test "auto-login signs the page in again after it signed out" do
    with_auto_login do
      delete session_path, as: :json
      assert_response :no_content

      get root_path
      assert_equal User::OWNER_EMAIL, inertia_props["props"]["account"]["email"]
    end
  end

  test "auto-login re-signs in after destroy without looping" do
    with_auto_login do
      delete session_path
      assert_redirected_to new_session_path

      follow_redirect!
      assert_redirected_to root_url

      follow_redirect!
      assert_response :success
    end
  end

  private
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
