require "test_helper"

class Every::ClientTest < ActiveSupport::TestCase
  REDIRECT_URI = EveryTestHelper::EVERY_CALLBACK

  # The verifier and its S256 challenge from RFC 7636, appendix B.
  VERIFIER = "dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"
  CHALLENGE = "E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM"

  test "an address Every does not hold is not known, and the lookup carries the key and the address" do
    with_fake_every do |fake|
      assert_not Every::Client.new.known?("new@example.com")

      asked = fake.requests.sole
      assert_equal [ "POST", "/api/v1/users/verify_user" ], [ asked.verb, asked.path ]
      assert_equal "test-key", asked.headers["x-api-key"]
      assert_equal({ "email" => "new@example.com" }, asked.json)
    end
  end

  test "an address Every holds is known" do
    with_fake_every do |fake|
      fake.know "member@example.com"

      assert Every::Client.new.known?("member@example.com")
    end
  end

  test "a lookup Every refuses is raised, and never reads as an address it does not hold" do
    with_fake_every do |fake|
      [ 401, 422, 500 ].each do |status|
        fake.refuse :lookup, status

        refused = assert_raises(Every::Refused) { Every::Client.new.known?("new@example.com") }
        assert_equal status, refused.status
      end
    end
  end

  test "a lookup that gets no answer is raised as Every out of reach" do
    with_fake_every do |fake|
      fake.hang_up_on :lookup

      assert_raises(Every::Unreachable) { Every::Client.new.known?("new@example.com") }
    end
  end

  test "an Every that takes the request and says nothing is given up on after the wait, and raised as out of reach" do
    with_fake_every do |fake|
      stub_const(Every::Client, :ANSWER_TIMEOUT, 0.2) do
        fake.say_nothing_on :lookup
        began = Process.clock_gettime(Process::CLOCK_MONOTONIC)

        assert_raises(Every::Unreachable) { Every::Client.new.known?("new@example.com") }
        assert_operator Process.clock_gettime(Process::CLOCK_MONOTONIC) - began, :<, 2, "the wait is the client's own, not Net::HTTP's minute"

        fake.say_nothing_on :create
        assert_raises(Every::Unreachable) { Every::Client.new.make_account("new@example.com") }
        assert_equal 1, fake.requests.count { |request| request.path == "/api/v1/users" }, "nothing is sent twice"
      end
    end
  end

  test "Every's host not answering at all is raised as Every out of reach" do
    with_every(api_key: "test-key", client_id: "test-client", client_secret: "test-secret", api_base: "http://127.0.0.1:1") do
      assert_raises(Every::Unreachable) { Every::Client.new.known?("new@example.com") }
    end
  end

  test "a call that goes wrong writes one error line with the status, and neither the key nor the body" do
    with_fake_every(api_key: "a-key-nobody-should-read") do |fake|
      fake.refuse :lookup, 500, "a body nobody should read"
      lines = logged { assert_raises(Every::Refused) { Every::Client.new.known?("new@example.com") } }

      assert_equal 1, lines.size, lines.inspect
      assert_match "500", lines.sole
      assert_no_match "a-key-nobody-should-read", lines.sole
      assert_no_match "a body nobody should read", lines.sole
      assert_no_match "new@example.com", lines.sole

      fake.hang_up_on :create
      lines = logged { assert_raises(Every::Unreachable) { Every::Client.new.make_account("new@example.com") } }

      assert_equal 1, lines.size, lines.inspect
      assert_no_match "a-key-nobody-should-read", lines.sole
      assert_no_match "new@example.com", lines.sole
    end
  end

  test "making an account sends the address under user and the door's tags under attribution, and nothing more" do
    with_fake_every do |fake|
      assert_equal :made, Every::Client.new.make_account("new@example.com")

      asked = fake.requests.sole
      assert_equal [ "POST", "/api/v1/users" ], [ asked.verb, asked.path ]
      assert_equal "test-key", asked.headers["x-api-key"]
      assert_equal({ "user" => { "email" => "new@example.com" },
                     "attribution" => { "utm_source" => "ambient.town", "utm_medium" => "referral", "utm_campaign" => "door" } },
        asked.json)

      held = fake.accounts.fetch("new@example.com")
      assert held[:made]
      assert_equal({ utm_source: "ambient.town", utm_medium: "referral", utm_campaign: "door" }, held[:tags])
    end
  end

  test "an address the stand-in made is known afterwards" do
    with_fake_every do
      assert_equal :made, Every::Client.new.make_account("new@example.com")
      assert Every::Client.new.known?("New@example.com")
    end
  end

  test "an address taken in the meantime answers taken and is not raised" do
    with_fake_every do |fake|
      fake.know "taken@example.com"

      assert_equal :taken, Every::Client.new.make_account("taken@example.com")
    end
  end

  test "an account Every will not save for another reason is raised, and does not read as taken" do
    with_fake_every do |fake|
      [ "Email is invalid", "Username has already been taken", "Email has already been taken and Name is too long" ].each do |sentence|
        fake.refuse :create, 500, sentence

        assert_raises(Every::Refused, sentence) { Every::Client.new.make_account("new@example.com") }
      end

      assert_empty fake.accounts
    end
  end

  test "a no to making an account that is not JSON, a proxy's error page, is raised and does not read as taken" do
    with_fake_every do |fake|
      fake.garble :create, 500

      refused = assert_raises(Every::Refused) { Every::Client.new.make_account("new@example.com") }
      assert_equal 500, refused.status
      assert_empty fake.accounts
    end
  end

  test "an address Every will not verify is raised, with neither the key nor Every's words in the message" do
    with_fake_every(api_key: "a-key-nobody-should-read") do |fake|
      fake.refuse :create, 403, "Email could not be verified"

      refused = assert_raises(Every::Refused) { Every::Client.new.make_account("new@example.com") }
      assert_equal 403, refused.status
      assert_no_match "a-key-nobody-should-read", refused.message
      assert_no_match "could not be verified", refused.message
    end
  end

  test "a yes to making an account that is not JSON is still a yes: nothing in it is read" do
    with_fake_every do |fake|
      fake.garble :create

      assert_equal :made, Every::Client.new.make_account("new@example.com")
    end
  end

  test "with a wrong key Every refuses both calls with 401" do
    with_fake_every do
      with_every(api_key: "another-key") do
        assert_equal 401, assert_raises(Every::Refused) { Every::Client.new.known?("new@example.com") }.status
        assert_equal 401, assert_raises(Every::Refused) { Every::Client.new.make_account("new@example.com") }.status
      end
    end
  end

  test "the authorize address has what Every's sign-in asks for and no campaign tag" do
    with_every(client_id: "an-id", client_secret: "a-secret", site_base: "https://every.example") do
      url = URI(Every::Client.new.authorize_url(redirect_uri: REDIRECT_URI, state: "a-state", verifier: VERIFIER))

      assert_equal "https://every.example/oauth/authorize", "#{url.scheme}://#{url.host}#{url.path}"
      assert_equal({ "client_id" => "an-id", "redirect_uri" => REDIRECT_URI, "response_type" => "code", "scope" => "basic_profile",
                     "code_challenge" => CHALLENGE, "code_challenge_method" => "S256", "state" => "a-state" },
        URI.decode_www_form(url.query).to_h)
      assert_no_match "utm_", url.query
      assert_no_match "a-secret", url.to_s
    end
  end

  test "a code Every issued, with the right verifier, yields the member's address in lower case" do
    with_fake_every do |fake|
      fake.member = "Member@Example.COM"
      code = approved_code

      assert_equal "member@example.com", Every::Client.new.address_for(code: code, verifier: VERIFIER, redirect_uri: REDIRECT_URI)

      token_call, userinfo_call = fake.requests.last(2)
      assert_equal [ "POST", "/oauth/token" ], [ token_call.verb, token_call.path ]
      assert_equal({ "grant_type" => "authorization_code", "client_id" => "test-client", "client_secret" => "test-secret",
                     "redirect_uri" => REDIRECT_URI, "code_verifier" => VERIFIER, "code" => code }, token_call.fields)
      assert_equal [ "GET", "/oauth/userinfo" ], [ userinfo_call.verb, userinfo_call.path ]
      assert_match(/\ABearer access-/, userinfo_call.headers["authorization"])
    end
  end

  test "a wrong code, a wrong verifier and a code used twice are each raised" do
    with_fake_every do
      client = Every::Client.new

      assert_raises(Every::Error) { client.address_for(code: "not-a-code", verifier: VERIFIER, redirect_uri: REDIRECT_URI) }
      assert_raises(Every::Error) { client.address_for(code: approved_code, verifier: "another-verifier", redirect_uri: REDIRECT_URI) }

      code = approved_code
      client.address_for(code: code, verifier: VERIFIER, redirect_uri: REDIRECT_URI)
      assert_raises(Every::Error) { client.address_for(code: code, verifier: VERIFIER, redirect_uri: REDIRECT_URI) }
    end
  end

  test "a wrong client secret is refused at the token call" do
    with_fake_every do
      code = approved_code

      with_every(client_secret: "another-secret") do
        assert_raises(Every::Refused) { Every::Client.new.address_for(code: code, verifier: VERIFIER, redirect_uri: REDIRECT_URI) }
      end
    end
  end

  test "a member whose userinfo has no address, and answers that are not JSON, are each raised" do
    with_fake_every do |fake|
      client = Every::Client.new

      fake.member = nil
      assert_raises(Every::Error) { client.address_for(code: approved_code, verifier: VERIFIER, redirect_uri: REDIRECT_URI) }

      fake.member = "member@example.com"
      fake.garble :userinfo
      assert_raises(Every::Error) { client.address_for(code: approved_code, verifier: VERIFIER, redirect_uri: REDIRECT_URI) }

      fake.garble :token
      assert_raises(Every::Error) { client.address_for(code: approved_code, verifier: VERIFIER, redirect_uri: REDIRECT_URI) }

      fake.hang_up_on :userinfo
      assert_raises(Every::Unreachable) { client.address_for(code: approved_code, verifier: VERIFIER, redirect_uri: REDIRECT_URI) }
    end
  end

  test "the stand-in sends nobody back to a return address it was not given" do
    with_fake_every do
      url = Every::Client.new.authorize_url(redirect_uri: "http://elsewhere.example/every/callback", state: "a-state", verifier: VERIFIER)
      response = Net::HTTP.get_response(URI(url))

      assert_equal "400", response.code
      assert_nil response["location"]
    end
  end

  test "a member who declines is sent back with an error and the state, and no code" do
    with_fake_every do |fake|
      fake.decline
      back = URI(answer_at_every(Every::Client.new.authorize_url(redirect_uri: REDIRECT_URI, state: "a-state", verifier: VERIFIER)))
      answer = URI.decode_www_form(back.query).to_h

      assert_equal "access_denied", answer["error"]
      assert_equal "a-state", answer["state"]
      assert_not answer.key?("code")
    end
  end

  private
    # The code Every sends the browser back with once the member has approved.
    def approved_code
      back = answer_at_every(Every::Client.new.authorize_url(redirect_uri: REDIRECT_URI, state: "a-state", verifier: VERIFIER))
      URI.decode_www_form(URI(back).query).to_h.fetch("code")
    end

    # The error lines the block wrote to the log.
    def logged
      written = StringIO.new
      listening = ActiveSupport::Logger.new(written, level: :error)
      Rails.logger.broadcast_to listening
      yield
      written.string.lines.map(&:chomp).reject(&:blank?)
    ensure
      Rails.logger.stop_broadcasting_to listening
    end
end
