require "test_helper"

class InviteRequestsControllerTest < ActionDispatch::IntegrationTest
  test "whoever reads the landing page leaves an address, without an account" do
    assert_difference -> { InviteRequest.count }, +1 do
      post invite_requests_path, params: { email_address: " Someone@Example.com " }
    end

    assert_redirected_to welcome_url
    assert_equal "someone@example.com", InviteRequest.sole.email_address

    with_early_access do
      let_in_by_early_access

      assert_difference -> { InviteRequest.count }, +1 do
        post invite_requests_path, params: { email_address: "someone.else@example.com" }
      end
      assert_redirected_to welcome_url
    end
  end

  # The form is on the landing page, which is behind early access: so is what the form sends.
  test "behind early access a stranger leaves none" do
    with_early_access do
      assert_no_difference -> { InviteRequest.count } do
        post invite_requests_path, params: { email_address: "someone@example.com" }
        assert_redirected_to new_early_access_path

        post invite_requests_path, params: { email_address: "someone@example.com" }, as: :json
        assert_response :forbidden
      end
    end
  end

  test "a browser too old for the instrument leaves an address all the same" do
    with_early_access do
      let_in_by_early_access

      TOO_OLD_FOR_THE_INSTRUMENT.each_with_index do |(name, user_agent), index|
        assert_difference -> { InviteRequest.count }, +1, name do
          post invite_requests_path, params: { email_address: "someone#{index}@example.com" }, headers: { "User-Agent" => user_agent }
        end
        assert_redirected_to welcome_url
      end
    end
  end

  test "they are thanked on the page they asked from" do
    with_early_access do
      let_in_by_early_access

      post invite_requests_path, params: { email_address: "someone@example.com" }, headers: { "Referer" => welcome_url }
      assert_redirected_to welcome_url

      follow_redirect!
      assert_equal "welcome/show", inertia_props["component"]
      assert_equal InviteRequestsController::THANKS, inertia_props["flash"]["notice"]
    end
  end

  test "asking twice is asking once, and is thanked the same" do
    post invite_requests_path, params: { email_address: "someone@example.com" }

    assert_no_difference -> { InviteRequest.count } do
      post invite_requests_path, params: { email_address: "SOMEONE@example.com" }
    end

    follow_redirect!
    assert_equal InviteRequestsController::THANKS, inertia_props["flash"]["notice"]
  end

  test "what is not an address is refused in words, and kept nowhere" do
    [ "nobody", "", nil, "a@b@c", "#{"a" * 250}@example.com" ].each do |not_an_address|
      assert_no_difference -> { InviteRequest.count } do
        post invite_requests_path, params: { email_address: not_an_address }
      end

      follow_redirect!
      assert_equal InviteRequestsController::NOT_AN_ADDRESS, inertia_props["props"]["errors"]["email_address"]
      assert_nil inertia_props.dig("flash", "notice")
    end
  end

  test "the form posts as a plain form, with no token" do
    with_forgery_protection do
      assert_difference -> { InviteRequest.count }, +1 do
        post invite_requests_path, params: { email_address: "someone@example.com" }
      end
    end
  end

  test "another site's page does not decide where the answer leads" do
    post invite_requests_path, params: { email_address: "someone@example.com" }, headers: { "Referer" => "https://elsewhere.example/page" }

    assert_redirected_to welcome_url
  end

  test "asking sends no mail" do
    assert_no_emails do
      post invite_requests_path, params: { email_address: "someone@example.com" }
    end
  end

  test "the owner reads the list, one address a line, oldest first" do
    InviteRequest.create!(email_address: "second@example.com", created_at: Time.utc(2026, 10, 6))
    InviteRequest.create!(email_address: "first@example.com", created_at: Time.utc(2026, 10, 5))
    sign_in_as(User.owner)

    get invite_requests_path

    assert_response :success
    assert_equal "text/plain", response.media_type
    assert_equal "2026-10-05 first@example.com\n2026-10-06 second@example.com", response.body
  end

  test "nobody else reads the list" do
    InviteRequest.create!(email_address: "someone@example.com")

    get invite_requests_path
    assert_redirected_to new_session_path

    sign_in_as(users(:other))
    get invite_requests_path
    assert_response :not_found
    assert_not_includes response.body, "someone@example.com"
  end

  private
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end

  test "an owner-only site takes no addresses" do
    with_owner_only do
      assert_no_difference -> { InviteRequest.count } do
        post invite_requests_path, params: { email_address: "someone@example.com" }
      end
      assert_redirected_to new_session_path
    end
  end
end
