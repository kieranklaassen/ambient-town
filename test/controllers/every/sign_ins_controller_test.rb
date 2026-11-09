require "test_helper"

class Every::SignInsControllerTest < ActionDispatch::IntegrationTest
  # Presses Sign in with Every, approves at the stand-in, and comes back. Answers the
  # address Every sent the browser back to.
  def sign_in_with_every(back: nil)
    post every_sign_in_path, params: { back: back }.compact
    assert_response :redirect
    back_from_every = answer_at_every(response.location)
    get back_from_every
    back_from_every
  end

  def signed_in_as
    get root_path
    inertia_props.dig("props", "account", "email")
  end

  test "with no client of Every's set up, nothing answers and the pages offer nothing" do
    post every_sign_in_path
    assert_response :not_found
    get every_callback_path, params: { code: "x", state: "y" }
    assert_response :not_found

    get new_session_path
    assert_equal false, inertia_props.dig("props", "everySignIn")
    get root_path
    assert_equal false, inertia_props.dig("props", "everySignIn")
  end

  test "with half of it set up, it stays off" do
    with_every(client_id: "test-client") do
      assert_not Every.sign_in?
      assert_match "EVERY_CLIENT_SECRET", Every.fault
    end
  end

  test "set up, the login page and the instrument offer it" do
    with_fake_every do
      get new_session_path
      assert_equal true, inertia_props.dig("props", "everySignIn")
      get root_path
      assert_equal true, inertia_props.dig("props", "everySignIn")
    end
  end

  test "the press sends the browser to Every's sign-in, asking for the member's profile and carrying the site's tags" do
    with_fake_every do |fake|
      post every_sign_in_path

      url = URI(response.location)
      query = URI.decode_www_form(url.query).to_h
      assert_equal "#{fake.url}/oauth/authorize", "#{url.scheme}://#{url.host}:#{url.port}#{url.path}"
      assert_equal "test-client", query["client_id"]
      assert_equal EVERY_CALLBACK, query["redirect_uri"]
      assert_equal "basic_profile", query["scope"]
      assert_equal "S256", query["code_challenge_method"]
      assert_equal "ambient.town", query["utm_source"]
      assert_equal "sign_in", query["utm_campaign"]
      assert_not_includes response.location, "test-secret"
    end
  end

  test "a first sign-in makes an account with Every's id, address and name, and signs the browser in to it" do
    with_fake_every do |fake|
      fake.member = { user_id: 42, email: " New.Member@Example.com ", name: "New Member" }

      assert_difference -> { User.count } do
        sign_in_with_every
      end

      assert_redirected_to root_url
      user = User.find_by!(every_user_id: "42")
      assert_equal "new.member@example.com", user.email_address
      assert_equal "New Member", user.name
      assert_not user.owner?
      assert_equal "new.member@example.com", signed_in_as
    end
  end

  test "signing in again opens the same account, and makes none" do
    with_fake_every do |fake|
      fake.member = { user_id: 42, email: "member@example.com", name: "A Member" }
      sign_in_with_every
      delete session_path

      assert_no_difference -> { User.count } do
        sign_in_with_every
      end
      assert_equal "member@example.com", signed_in_as
    end
  end

  test "the account stays the member's when Every later has another address for them" do
    with_fake_every do |fake|
      fake.member = { user_id: 42, email: "member@example.com", name: "A Member" }
      sign_in_with_every
      delete session_path

      fake.member = { user_id: 42, email: "moved@example.com", name: "A Member" }
      assert_no_difference -> { User.count } do
        sign_in_with_every
      end
      assert_equal "member@example.com", signed_in_as
    end
  end

  test "an address that is already another account's is not signed in to" do
    with_fake_every do |fake|
      fake.member = { user_id: 42, email: users(:other).email_address, name: "Someone" }

      assert_no_difference -> { User.count } do
        sign_in_with_every
      end

      assert_redirected_to new_session_path
      assert_not cookies[:session_id].present?
      follow_redirect!
      assert_equal Every::SignInsController::TAKEN, inertia_props.dig("props", "errors", "email_address")
    end
  end

  test "the owner's address is never signed in to or made by Every" do
    with_fake_every do |fake|
      User.where(email_address: User::OWNER_EMAIL).delete_all
      fake.member = { user_id: 42, email: User::OWNER_EMAIL, name: "Not the owner" }

      assert_no_difference -> { User.count } do
        sign_in_with_every
      end
      assert_redirected_to new_session_path
      assert_not cookies[:session_id].present?
    end
  end

  test "a name Every gives that is no name here is left for the person to give" do
    with_fake_every do |fake|
      fake.member = { user_id: 42, email: "member@example.com", name: "me@example.com" }
      sign_in_with_every
      assert_nil User.find_by!(every_user_id: "42").name

      fake.member = { user_id: 43, email: "long@example.com", name: "x" * 60 }
      delete session_path
      sign_in_with_every
      assert_equal "x" * 40, User.find_by!(every_user_id: "43").name
    end
  end

  test "a member who declines at Every is told so and is not signed in" do
    with_fake_every do |fake|
      fake.decline
      sign_in_with_every

      assert_redirected_to new_session_path
      assert_not cookies[:session_id].present?
      follow_redirect!
      assert_equal Every::SignInsController::CALLED_OFF, inertia_props.dig("props", "errors", "email_address")
    end
  end

  test "a return to a browser that did not press is refused, and so is one whose state is not the press's" do
    with_fake_every do
      get every_callback_path, params: { code: "code", state: "state" }
      assert_redirected_to new_session_path
      follow_redirect!
      assert_equal Every::SignInsController::ANOTHER_BROWSER, inertia_props.dig("props", "errors", "email_address")

      post every_sign_in_path
      back = URI(answer_at_every(response.location))
      query = URI.decode_www_form(back.query).to_h
      get every_callback_path, params: { code: query["code"], state: "another" }
      assert_redirected_to new_session_path
      assert_not cookies[:session_id].present?
    end
  end

  test "a return is taken once" do
    with_fake_every do
      back = sign_in_with_every
      delete session_path

      get back
      assert_redirected_to new_session_path
      assert_not cookies[:session_id].present?
    end
  end

  test "when Every refuses the code or cannot be read, nobody is signed in and the person is told" do
    with_fake_every do |fake|
      fake.refuse :token, 500
      sign_in_with_every
      assert_redirected_to new_session_path
      follow_redirect!
      assert_equal Every::SignInsController::UNREACHABLE, inertia_props.dig("props", "errors", "email_address")

      fake.refuse :userinfo, 401
      sign_in_with_every
      assert_redirected_to new_session_path
      assert_not cookies[:session_id].present?
    end
  end

  test "the browser comes back to the page it pressed on, and never to another site" do
    with_fake_every do |fake|
      sign_in_with_every(back: "/?piece=1")
      assert_redirected_to "/?piece=1"

      delete session_path
      fake.member = { user_id: 2, email: "two@example.com", name: "Two" }
      sign_in_with_every(back: "//elsewhere.example/")
      assert_redirected_to root_url

      delete session_path
      sign_in_with_every(back: "https://elsewhere.example/")
      assert_redirected_to root_url
    end
  end

  test "a browser already signed in is sent back without asking Every" do
    with_fake_every do |fake|
      sign_in_as users(:other)
      post every_sign_in_path, params: { back: "/" }
      assert_redirected_to "/"
      assert_empty fake.requests
    end
  end

  test "a site that is its owner's alone has no Sign in with Every" do
    with_fake_every do
      with_owner_only do
        assert_not Every.sign_in?
        post every_sign_in_path
        assert_response :not_found
      end
    end
  end

  test "while the site asks for its code, signing in with Every lets the browser past it, as a password does" do
    with_fake_every do
      with_early_access do
        sign_in_with_every
        assert_redirected_to root_url
        assert cookies[:early_access].present?

        get root_path
        assert_response :success
      end
    end
  end
end
