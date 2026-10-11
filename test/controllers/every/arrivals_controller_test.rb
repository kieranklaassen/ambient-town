require "test_helper"

class Every::ArrivalsControllerTest < ActionDispatch::IntegrationTest
  PASSWORD = "let me in"
  LANDING_PAGE = EarlyAccessGate::LANDING_PAGE
  TAGS = { utm_source: "ambient.town", utm_medium: "referral", utm_campaign: "door" }.freeze

  setup { @owner = users(:owner) }

  test "AE1: a new address typed on the landing page gets an Every account with the door's tags, an entry, and the instrument" do
    with_door do |fake|
      assert_no_difference [ -> { User.count }, -> { Session.count } ] do
        post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }
      end

      assert_redirected_to root_url
      assert cookies[:early_access].present?
      assert_equal TAGS, fake.accounts.fetch("new@example.com")[:tags]
      assert_equal [ [ "new@example.com", "made" ] ], EveryArrival.pluck(:email_address, :kind)

      follow_redirect!
      assert_equal "live/index", inertia_props["component"]
    end
  end

  test "AE2: an address Every already holds makes no account and no entry, and is told once to sign in with Every" do
    with_door do |fake|
      fake.know "member@example.com"
      post every_arrivals_path, params: { email_address: "member@example.com", from: LANDING_PAGE }

      assert_redirected_to root_url(anchor: "door")
      assert_not cookies[:early_access].present?
      assert_equal [ "/api/v1/users/verify_user" ], fake.requests.map(&:path)
      assert_empty EveryArrival.all

      follow_redirect!
      assert_equal "welcome/show", inertia_props["component"]
      assert_equal Every::ArrivalsController::KNOWN, inertia_props["props"]["errors"]["every"]
      assert_nil inertia_props["props"]["errors"]["email_address"]

      get root_path
      assert_nil inertia_props["props"]["errors"]["every"], "it is said once"
    end
  end

  test "AE4: the address of an Ambient Town account lets the browser in and signs nobody in" do
    piece = @owner.arrangements.create!(name: "Dusk", score: { "id" => "ambient-live", "tracks" => [], "groups" => [ { "id" => "clips" } ] })

    with_door do
      assert_no_difference [ -> { User.count }, -> { Session.count } ] do
        post every_arrivals_path, params: { email_address: @owner.email_address, from: LANDING_PAGE }
      end

      assert_redirected_to root_url
      assert_not cookies[:session_id].present?

      follow_redirect!
      assert_nil inertia_props["props"]["account"]

      get arrangements_path, as: :json
      assert_response :unauthorized
      get arrangement_path(piece), as: :json
      assert_response :unauthorized
    end
  end

  test "AE6: Every out of reach lets nobody in, writes nothing, and says a code still works" do
    %i[ lookup create ].each do |call|
      with_door do |fake|
        fake.hang_up_on call
        post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }

        assert_redirected_to root_url(anchor: "door")
        assert_not cookies[:early_access].present?
        assert_empty EveryArrival.all

        follow_redirect!
        assert_equal Every::ArrivalsController::UNREACHABLE, inertia_props["props"]["errors"]["email_address"]
      end
    end
  end

  test "AE8: a sixth post within a minute is told to wait, and Every is asked nothing for it" do
    with_door do |fake|
      with_attempts_counted do
        5.times do |turn|
          fake.know "member#{turn}@example.com"
          post every_arrivals_path, params: { email_address: "member#{turn}@example.com", from: LANDING_PAGE }
        end
        assert_equal 5, fake.requests.size

        post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }
        assert_redirected_to root_url(anchor: "door")
        assert_equal 5, fake.requests.size
        assert_not cookies[:early_access].present?

        follow_redirect!
        assert_equal Every::ArrivalsController::TOO_MANY, inertia_props["props"]["errors"]["email_address"]
      end
    end
  end

  test "AE10: a browser the door let in is answered as one the code let in is" do
    with_door do
      by_code = open_session
      by_code.post early_access_path, params: { password: PASSWORD }
      post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }

      [ by_code, self ].each do |browser|
        browser.post arrangements_path, params: { name: "Dusk", score: { id: "ambient-live", tracks: [], groups: [ { id: "clips" } ] } }, as: :json
        browser.assert_response :unauthorized
        browser.get library_sounds_path, as: :json
        browser.assert_response :unauthorized
        browser.get download_path
        browser.assert_response :success
      end

      assert by_code.cookies[:early_access].present?
      assert cookies[:early_access].present?
    end
  end

  test "text that is not an address is told so, and Every is asked nothing" do
    with_door do |fake|
      [ "", "nobody", "no body@example.com", "#{"a" * 250}@example.com" ].each do |not_an_address|
        post every_arrivals_path, params: { email_address: not_an_address, from: LANDING_PAGE }
        assert_redirected_to root_url(anchor: "door")

        follow_redirect!
        assert_equal Every::ArrivalsController::NOT_AN_ADDRESS, inertia_props["props"]["errors"]["email_address"], not_an_address.inspect
      end

      post every_arrivals_path, params: { email_address: { nested: "new@example.com" }, from: LANDING_PAGE }
      assert_redirected_to root_url(anchor: "door")
      post every_arrivals_path, params: { from: LANDING_PAGE }
      assert_redirected_to root_url(anchor: "door")

      assert_empty fake.requests
      assert_not cookies[:early_access].present?
    end
  end

  test "an address Every refuses, or will not save, lets nobody in and says a code still works" do
    [ [ 403, "Email could not be verified" ], [ 500, "Email is invalid" ] ].each do |status, sentence|
      with_door do |fake|
        fake.refuse :create, status, sentence
        post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }

        assert_redirected_to root_url(anchor: "door")
        assert_not cookies[:early_access].present?
        assert_empty EveryArrival.all

        follow_redirect!
        assert_equal Every::ArrivalsController::REFUSED, inertia_props["props"]["errors"]["email_address"]
      end
    end
  end

  test "a lookup Every refuses makes no account" do
    with_door do |fake|
      with_every(api_key: "another-key") do
        post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }
      end

      assert_redirected_to root_url(anchor: "door")
      assert_equal [ "/api/v1/users/verify_user" ], fake.requests.map(&:path)
      assert_empty fake.accounts

      follow_redirect!
      assert_equal Every::ArrivalsController::REFUSED, inertia_props["props"]["errors"]["email_address"]
    end
  end

  test "over the day's ceiling a new address gets no account and an error is logged, and a known one is still told to sign in" do
    with_door do |fake|
      with_ceiling(2) do
        EveryArrival.create!(email_address: "earlier@example.com", kind: "made", created_at: 25.hours.ago)
        EveryArrival.create!(email_address: "member@example.com", kind: "member")
        EveryArrival.create!(email_address: "first@example.com", kind: "made")

        post every_arrivals_path, params: { email_address: "second@example.com", from: LANDING_PAGE }
        assert_redirected_to root_url
        cookies.delete("early_access")

        lines = logged do
          post every_arrivals_path, params: { email_address: "third@example.com", from: LANDING_PAGE }
        end
        assert_redirected_to root_url(anchor: "door")
        assert_not cookies[:early_access].present?
        assert_not fake.accounts.key?("third@example.com")
        assert_equal [ "/api/v1/users/verify_user" ], fake.requests.last(1).map(&:path)
        assert_equal 1, lines.count { |line| line.include?("ceiling") }, lines.inspect
        assert lines.none? { |line| line.include?("third@example.com") }

        follow_redirect!
        assert_equal Every::ArrivalsController::FULL, inertia_props["props"]["errors"]["email_address"]

        fake.know "known@example.com"
        post every_arrivals_path, params: { email_address: "known@example.com", from: LANDING_PAGE }
        follow_redirect!
        assert_equal Every::ArrivalsController::KNOWN, inertia_props["props"]["errors"]["every"]
      end
    end
  end

  test "the ceiling is 500 accounts in a day, and 20 of them for one network address" do
    assert_equal 500, Every::ACCOUNTS_A_DAY
    assert_equal 20, Every::ACCOUNTS_A_DAY_FROM_ONE_NETWORK_ADDRESS
  end

  test "one network address is made its share of the day's accounts and no more, and what makes none is not counted" do
    with_door do |fake|
      with_attempts_counted do
        stub_const(Every, :ACCOUNTS_A_DAY_FROM_ONE_NETWORK_ADDRESS, 2) do
          fake.know "known@example.com"
          post every_arrivals_path, params: { email_address: "nobody", from: LANDING_PAGE }
          post every_arrivals_path, params: { email_address: "known@example.com", from: LANDING_PAGE }

          %w[ first@example.com second@example.com ].each do |address|
            post every_arrivals_path, params: { email_address: address, from: LANDING_PAGE }
            assert_redirected_to root_url
            cookies.delete("early_access")
          end

          # The tries of the minute are over, and the day is not.
          travel 2.minutes

          lines = logged do
            post every_arrivals_path, params: { email_address: "third@example.com", from: LANDING_PAGE }
          end
          assert_redirected_to root_url(anchor: "door")
          assert_not cookies[:early_access].present?
          assert_equal %w[ first@example.com second@example.com ], fake.accounts.select { |_, account| account[:made] }.keys
          assert_equal [ "/api/v1/users/verify_user" ], fake.requests.last(1).map(&:path)
          assert_equal 1, lines.count { |line| line.include?("one network address") }, lines.inspect
          assert lines.none? { |line| line.include?("third@example.com") }

          follow_redirect!
          assert_equal Every::ArrivalsController::FULL_FROM_HERE, inertia_props["props"]["errors"]["email_address"]

          post every_arrivals_path, params: { email_address: "known@example.com", from: LANDING_PAGE }
          follow_redirect!
          assert_equal Every::ArrivalsController::KNOWN, inertia_props["props"]["errors"]["every"]

          elsewhere = open_session
          elsewhere.remote_addr = "203.0.113.9"
          elsewhere.post every_arrivals_path, params: { email_address: "fourth@example.com", from: LANDING_PAGE }
          elsewhere.assert_redirected_to root_url
        end
      end
    end
  end

  test "a browser already let in, by the code or by an account's sign-in, is sent to the instrument and Every is asked nothing" do
    with_door do |fake|
      post early_access_path, params: { password: PASSWORD }
      post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }
      assert_redirected_to root_url

      signed_in = open_session
      signed_in.post session_path, params: { email_address: @owner.email_address, password: "password" }
      signed_in.post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }
      signed_in.assert_redirected_to root_url

      assert_empty fake.requests
      assert_empty EveryArrival.all
    end
  end

  test "an address typed with capital letters and spaces around it makes one account and one entry in lower case" do
    with_door do |fake|
      post every_arrivals_path, params: { email_address: "  New@Example.COM ", from: LANDING_PAGE }

      assert_redirected_to root_url
      assert_equal [ "new@example.com" ], fake.accounts.keys
      assert_equal "new@example.com", fake.requests.last.json["user"]["email"]
      assert_equal [ "new@example.com" ], EveryArrival.pluck(:email_address)
    end
  end

  test "the door sends no mail" do
    with_door do |fake|
      fake.know "member@example.com"

      assert_no_emails do
        post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }
        cookies.delete("early_access")
        post every_arrivals_path, params: { email_address: "member@example.com", from: LANDING_PAGE }
        post every_arrivals_path, params: { email_address: "nobody", from: LANDING_PAGE }
      end

      assert fake.requests.none? { |request| request.json.key?("verify_email") }
    end
  end

  test "at the radio's address the post is sent on to the site, and Every is asked nothing" do
    with_door do |fake|
      host! "radio.www.example.com"
      post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }

      assert_equal "http://www.example.com/every/arrivals", response.location
      assert_empty fake.requests
      assert_not cookies[:early_access].present?
    end
  end

  test "an address taken between the lookup and the making is told to sign in with Every, and no entry is written" do
    with_door do |fake|
      fake.refuse :create, 500, "Email has already been taken"
      post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }

      assert_redirected_to root_url(anchor: "door")
      assert_not cookies[:early_access].present?
      assert_empty EveryArrival.all

      follow_redirect!
      assert_equal Every::ArrivalsController::KNOWN, inertia_props["props"]["errors"]["every"]
    end
  end

  test "a new address sent twice makes one account and one entry, and the second is told to sign in with Every" do
    with_door do |fake|
      post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }
      assert_redirected_to root_url

      # The browser that pressed twice, or lost the first answer, holds nothing from it.
      cookies.delete("early_access")
      post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }

      assert_redirected_to root_url(anchor: "door")
      assert_not cookies[:early_access].present?
      assert_equal [ "new@example.com" ], fake.accounts.keys
      assert_equal [ [ "new@example.com", "made" ] ], EveryArrival.pluck(:email_address, :kind)

      follow_redirect!
      assert_equal Every::ArrivalsController::KNOWN, inertia_props["props"]["errors"]["every"]

      # The way in that is left: the address comes back as a member, to the entry it has.
      fake.member = "new@example.com"
      post every_sign_in_path, params: { from: LANDING_PAGE }
      get answer_at_every(response.location)

      assert_redirected_to root_url
      assert cookies[:early_access].present?
      assert_equal [ [ "new@example.com", "made" ] ], EveryArrival.pluck(:email_address, :kind)
    end
  end

  test "an Every that takes the post and says nothing lets nobody in, and says a code still works" do
    with_door do |fake|
      stub_const(Every::Client, :ANSWER_TIMEOUT, 0.2) do
        fake.say_nothing_on :lookup
        post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }

        assert_redirected_to root_url(anchor: "door")
        assert_not cookies[:early_access].present?
        assert_empty EveryArrival.all

        follow_redirect!
        assert_equal Every::ArrivalsController::UNREACHABLE, inertia_props["props"]["errors"]["email_address"]
      end
    end
  end

  test "it is taken from this site's own pages: another site's form is refused, before a try is counted" do
    with_door do |fake|
      with_forgery_protection do
        post every_arrivals_path, params: { email_address: "new@example.com" }, headers: { "Origin" => "https://elsewhere.example" }
        assert_response :forbidden

        post every_arrivals_path, params: { email_address: "new@example.com" }, headers: { "Origin" => "null" }
        assert_response :forbidden
        assert_empty fake.requests

        post every_arrivals_path, params: { email_address: "new@example.com" }, headers: { "Origin" => "http://www.example.com" }
        assert_redirected_to root_url
      end
    end

    # The tries are counted by a filter of their own, which has no name: it is the one after.
    filters = Every::ArrivalsController._process_action_callbacks.select { |callback| callback.kind == :before }.map(&:filter)
    assert_operator filters.index(:require_this_site), :<, filters.rindex { |filter| filter.is_a?(Proc) }
  end

  test "the landing page has no token to send, so none is asked for where forged requests are refused" do
    with_door do
      with_forgery_protection do
        get root_path
        assert_response :success

        post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }
        assert_redirected_to root_url
        assert cookies[:early_access].present?
      end
    end
  end

  test "typed on the page that asks for the code, a sentence comes back to that page" do
    with_door do |fake|
      fake.know "member@example.com"
      post every_arrivals_path, params: { email_address: "member@example.com", from: "code" }
      assert_redirected_to new_early_access_path

      follow_redirect!
      assert_equal "auth/early-access", inertia_props["component"]
      assert_equal Every::ArrivalsController::KNOWN, inertia_props["props"]["errors"]["every"]

      post every_arrivals_path, params: { email_address: "nobody" }
      assert_redirected_to new_early_access_path
    end
  end

  test "someone who was asked for the code at a page is led to that page once let in" do
    with_door do
      get download_path
      assert_redirected_to new_early_access_path

      post every_arrivals_path, params: { email_address: "new@example.com", from: "code" }
      assert_redirected_to download_url
    end
  end

  test "with the door off the post is not found, and Every is asked nothing" do
    with_fake_every do |fake|
      post every_arrivals_path, params: { email_address: "new@example.com" }
      assert_response :not_found, "no site code"

      with_early_access(PASSWORD) do
        with_owner_only do
          post every_arrivals_path, params: { email_address: "new@example.com" }
          assert_response :not_found, "a site that is its owner's alone"
        end

        with_every(client_secret: nil) do
          post every_arrivals_path, params: { email_address: "new@example.com" }
          assert_response :not_found, "a setting missing"
        end
      end

      assert_empty fake.requests
      assert_empty EveryArrival.all
    end

    with_early_access(PASSWORD) do
      post every_arrivals_path, params: { email_address: "new@example.com" }
      assert_response :not_found, "no settings"
    end
  end

  test "a browser too old for the instrument is not let in by the door, and Every is asked nothing" do
    with_door do |fake|
      TOO_OLD_FOR_THE_INSTRUMENT.each do |name, user_agent|
        post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }, headers: { "User-Agent" => user_agent }
        assert_response :not_acceptable, name
      end

      assert_empty fake.requests
    end
  end

  test "the address is in nothing the request leaves behind but the entry: not where it is sent, the page or the log" do
    with_door do |fake|
      fake.know "member@example.com"

      written = everything_logged do
        post every_arrivals_path, params: { email_address: "member@example.com", from: LANDING_PAGE }
        assert_no_match "member@example.com", response.location
        follow_redirect!
        assert_no_match "member@example.com", response.body

        post every_arrivals_path, params: { email_address: "new@example.com", from: LANDING_PAGE }
        assert_no_match "new@example.com", response.location
      end

      assert_match "every/arrivals", written, "the log was not being read: this would pass for the wrong reason"
      assert_no_match "member@example.com", written
      assert_no_match "new@example.com", written
    end
  end

  test "the owner reads the list as text: the counts, then a line an entry, oldest first" do
    EveryArrival.create!(email_address: "later@example.com", kind: "member", created_at: Time.utc(2026, 10, 6, 9))
    EveryArrival.create!(email_address: "sooner@example.com", kind: "made", created_at: Time.utc(2026, 10, 5, 23, 59))
    sign_in_as(User.owner)

    get every_arrivals_path

    assert_response :success
    assert_equal "text/plain", response.media_type
    assert_equal [ "made 1, member 1, made in the last 24 hours 0", "2026-10-05 made sooner@example.com", "2026-10-06 member later@example.com" ],
      response.body.lines.map(&:chomp)
  end

  test "the list is the owner's whatever the door's state, and nobody else's" do
    get every_arrivals_path
    assert_redirected_to new_session_path

    sign_in_as(users(:other))
    get every_arrivals_path
    assert_response :not_found

    sign_in_as(User.owner)
    get every_arrivals_path
    assert_response :success, "with the door off"

    with_door do
      get every_arrivals_path
      assert_response :success, "with the door on"
    end
  end

  private
    def with_ceiling(accounts)
      previous = Every::ACCOUNTS_A_DAY
      Every.send(:remove_const, :ACCOUNTS_A_DAY)
      Every.const_set(:ACCOUNTS_A_DAY, accounts)
      yield
    ensure
      Every.send(:remove_const, :ACCOUNTS_A_DAY)
      Every.const_set(:ACCOUNTS_A_DAY, previous)
    end

    # The test environment's cache keeps nothing, so there no limiter counts. Each limiter
    # holds the store it was given when its controller was read, so that store is the one
    # to count: for as long as the block runs it counts in a store that keeps what it is given.
    def with_attempts_counted
      counting = ActiveSupport::Cache::MemoryStore.new
      held = Every::ArrivalsController.cache_store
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

    # The whole of what Rails writes down while the block runs, at the level the tests log at
    # (debug, so the SQL and its values too).
    def everything_logged
      written = StringIO.new
      listening = ActiveSupport::Logger.new(written)
      Rails.logger.broadcast_to listening
      yield
      written.string
    ensure
      Rails.logger.stop_broadcasting_to listening
    end
end
