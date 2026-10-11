require "test_helper"

class Every::SignInsControllerTest < ActionDispatch::IntegrationTest
  PASSWORD = "let me in"
  LANDING_PAGE = EveryDoor::LANDING_PAGE

  test "a press sends the browser to Every's sign-in, with a state and a challenge the session keeps the other half of" do
    with_door do |fake|
      post every_sign_in_path, params: { from: LANDING_PAGE }

      assert_response :see_other
      url = URI(response.location)
      asked = URI.decode_www_form(url.query).to_h

      assert_equal "#{fake.url}/oauth/authorize", "#{url.scheme}://#{url.host}:#{url.port}#{url.path}"
      assert_equal %w[ client_id code_challenge code_challenge_method redirect_uri response_type scope state ], asked.keys.sort
      assert_equal [ "test-client", "http://www.example.com/every/callback", "code", "basic_profile", "S256" ],
        asked.values_at("client_id", "redirect_uri", "response_type", "scope", "code_challenge_method")
      assert_no_match "utm_", url.query

      assert_equal session[:every_state], asked["state"]
      assert_equal Base64.urlsafe_encode64(Digest::SHA256.digest(session[:every_verifier]), padding: false), asked["code_challenge"]
      assert_no_match session[:every_verifier], response.location
      assert_empty fake.requests, "the press asks Every nothing"
    end
  end

  test "the return address is on the host the press came to" do
    with_door do
      host! "ambient.example"
      post every_sign_in_path

      assert_equal "http://ambient.example/every/callback", URI.decode_www_form(URI(response.location).query).to_h["redirect_uri"]
    end
  end

  test "a press from a browser already let in goes to the instrument" do
    with_door do
      post early_access_path, params: { password: PASSWORD }
      post every_sign_in_path, params: { from: LANDING_PAGE }

      assert_redirected_to root_url
      assert_nil session[:every_state]
    end
  end

  test "it is taken from this site's own pages, and without a token where forged requests are refused" do
    with_door do
      with_forgery_protection do
        post every_sign_in_path, headers: { "Origin" => "https://elsewhere.example" }
        assert_response :forbidden
        assert_nil session[:every_state]

        get root_path
        post every_sign_in_path, params: { from: LANDING_PAGE }, headers: { "Origin" => "http://www.example.com" }
        assert_response :see_other
      end
    end
  end

  test "with the door off the press is not found" do
    with_fake_every do
      post every_sign_in_path
      assert_response :not_found

      with_early_access(PASSWORD) do
        with_owner_only do
          post every_sign_in_path
          assert_response :not_found
        end
      end
    end

    with_early_access(PASSWORD) do
      post every_sign_in_path
      assert_response :not_found
    end
  end

  private
    def with_door
      with_fake_every do |fake|
        with_early_access(PASSWORD) { yield fake }
      end
    end

    # As production is set: the test environment turns the check for forged requests off.
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
