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
end
