require "test_helper"

class Every::CallbacksControllerTest < ActionDispatch::IntegrationTest
  LANDING_PAGE = EarlyAccessGate::LANDING_PAGE

  setup { @owner = users(:owner) }

  test "AE3: a member who approves at Every is let in, with an entry as a member" do
    with_door do |fake|
      fake.member = "member@example.com"
      press

      assert_no_difference [ -> { User.count }, -> { Session.count } ] do
        come_back
      end
      assert_redirected_to root_url
      assert cookies[:early_access].present?
      assert_equal [ [ "member@example.com", "member" ] ], EveryArrival.pluck(:email_address, :kind)

      follow_redirect!
      assert_equal "live/index", inertia_props["component"]
    end
  end

  test "AE5: someone the site made an account for a week ago comes back as a member to the same entry" do
    made = EveryArrival.create!(email_address: "new@example.com", kind: "made", created_at: 1.week.ago)

    with_door do |fake|
      fake.member = "new@example.com"
      press
      come_back

      assert_redirected_to root_url
      assert_equal [ made ], EveryArrival.all.to_a
      assert_equal [ "made", made.created_at ], EveryArrival.sole.then { |entry| [ entry.kind, entry.created_at ] }
    end
  end

  test "AE9: a member who declines at Every is not let in, and is told so once" do
    with_door do |fake|
      fake.decline
      press
      come_back

      assert_redirected_to root_url(anchor: "door")
      assert_not cookies[:early_access].present?
      assert_empty EveryArrival.all
      assert_equal [ "/oauth/authorize" ], fake.requests.map(&:path)

      follow_redirect!
      assert_equal "welcome/show", inertia_props["component"]
      assert_equal Every::CallbacksController::DECLINED, inertia_props["props"]["errors"]["every"]

      get root_path
      assert_nil inertia_props["props"]["errors"]["every"], "it is said once"
    end
  end

  test "AE4: a member whose address is an Ambient Town account's is let in and signed in to nothing" do
    with_door do |fake|
      fake.member = @owner.email_address
      press

      assert_no_difference [ -> { User.count }, -> { Session.count } ] do
        come_back
      end
      assert_redirected_to root_url
      assert_not cookies[:session_id].present?

      follow_redirect!
      assert_nil inertia_props["props"]["account"]
      get arrangements_path, as: :json
      assert_response :unauthorized
    end
  end

  test "a return with another state, or to a browser that never pressed, is told to press again, and Every is asked nothing" do
    with_door do |fake|
      press
      callback = URI(answer_at_every(response.location))
      get "#{callback.path}?#{URI.encode_www_form(URI.decode_www_form(callback.query).to_h.merge("state" => "another"))}"

      assert_redirected_to root_url(anchor: "door")
      assert_not cookies[:early_access].present?
      follow_redirect!
      assert_equal Every::CallbacksController::PRESS_AGAIN, inertia_props["props"]["errors"]["every"]

      # A login link Every mailed, opened in another browser: the return has no session there.
      press
      callback = answer_at_every(response.location)
      elsewhere = open_session
      elsewhere.get callback
      elsewhere.assert_redirected_to root_url(anchor: "door")
      assert_not elsewhere.cookies[:early_access].present?

      assert_equal [ "/oauth/authorize" ], fake.requests.map(&:path).uniq
      assert_empty EveryArrival.all

      # A press from that browser then succeeds.
      elsewhere.post every_sign_in_path, params: { from: LANDING_PAGE }
      elsewhere.get answer_at_every(elsewhere.response.location)
      elsewhere.assert_redirected_to root_url
      assert elsewhere.cookies[:early_access].present?
    end
  end

  test "a return is answered once: opened again in the browser it let in, it leads to the instrument and writes nothing" do
    with_door do |fake|
      press
      callback = answer_at_every(response.location)
      get callback
      assert_redirected_to root_url
      asked = fake.requests.size

      get callback
      assert_redirected_to root_url
      assert_equal asked, fake.requests.size
      assert_equal 1, EveryArrival.count
    end
  end

  test "a return opened again in a browser that was not let in finds nothing in the session, and its code is spent" do
    with_door do |fake|
      fake.hang_up_on :userinfo
      press
      callback = answer_at_every(response.location)
      get callback
      assert_nil session[:every_state]
      assert_nil session[:every_verifier]
      assert_nil session[:every_from]

      get callback
      follow_redirect!
      assert_equal Every::CallbacksController::PRESS_AGAIN, inertia_props["props"]["errors"]["every"]
    end
  end

  test "two presses from two tabs: the second state replaces the first, so the first tab's return is told to press again" do
    with_door do
      press
      first = answer_at_every(response.location)
      press
      second = answer_at_every(response.location)

      get first
      assert_redirected_to root_url(anchor: "door")
      follow_redirect!
      assert_equal Every::CallbacksController::PRESS_AGAIN, inertia_props["props"]["errors"]["every"]

      get second
      assert_redirected_to root_url(anchor: "door"), "the first return spent what the session kept"
    end
  end

  test "a sign-in Every does not complete lets nobody in and says so" do
    stumbles = { "the token call refused" => ->(fake) { fake.refuse :token, 400 },
                 "userinfo hung up on" => ->(fake) { fake.hang_up_on :userinfo },
                 "userinfo with no address" => ->(fake) { fake.member = nil },
                 "userinfo that is not JSON" => ->(fake) { fake.garble :userinfo },
                 "an address the list will not keep" => ->(fake) { fake.member = "not an address" } }

    stumbles.each do |name, stumble|
      with_door do |fake|
        stumble.call(fake)
        press
        come_back

        assert_redirected_to root_url(anchor: "door"), name
        assert_not cookies[:early_access].present?, name
        assert_empty EveryArrival.all, name

        follow_redirect!
        assert_equal Every::CallbacksController::INCOMPLETE, inertia_props["props"]["errors"]["every"], name
      end
    end
  end

  test "the address Every gives is kept in lower case, and found there" do
    EveryArrival.create!(email_address: "member@example.com", kind: "member")

    with_door do |fake|
      fake.member = "Member@Example.COM"
      press
      come_back

      assert_redirected_to root_url
      assert_equal [ "member@example.com" ], EveryArrival.pluck(:email_address)
    end
  end

  test "a press from the page that asks for the code comes back to that page, and the page the gate remembered is kept" do
    with_door do |fake|
      get download_path
      assert_redirected_to new_early_access_path

      fake.decline
      press from: "code"
      come_back
      assert_redirected_to new_early_access_path

      follow_redirect!
      assert_equal "auth/early-access", inertia_props["component"]
      assert_equal Every::CallbacksController::DECLINED, inertia_props["props"]["errors"]["every"]

      press from: "code"
      come_back
      assert_redirected_to download_url
    end
  end

  test "an eleventh return within three minutes is told to wait, and Every is asked nothing for it" do
    with_door do |fake|
      with_attempts_counted do
        10.times { get every_callback_path, params: { code: "not-a-code", state: "another" } }
        follow_redirect!
        assert_equal Every::CallbacksController::PRESS_AGAIN, inertia_props["props"]["errors"]["every"], "the tenth is still answered"

        press
        asked = fake.requests.size
        come_back

        assert_redirected_to root_url(anchor: "door")
        assert_not cookies[:early_access].present?
        assert_equal asked + 1, fake.requests.size, "the browser's own visit to Every, and no call from the site"

        follow_redirect!
        assert_equal Every::CallbacksController::TOO_MANY, inertia_props["props"]["errors"]["every"]
      end
    end
  end

  test "with the door off the return is not found" do
    with_fake_every do
      get every_callback_path, params: { code: "a-code", state: "a-state" }
      assert_response :not_found
    end
  end

  test "nothing Every handed over is kept: no session key, cookie or column holds the code or the access token" do
    with_door do |fake|
      press
      callback = answer_at_every(response.location)
      code = URI.decode_www_form(URI(callback).query).to_h.fetch("code")
      get callback
      assert_redirected_to root_url

      access_token = fake.requests.last.headers["authorization"].delete_prefix("Bearer ")
      kept = [ session.to_h.to_s, cookies.to_hash.to_s, EveryArrival.sole.attributes.to_s ].join
      assert_match(/\Aaccess-/, access_token)
      assert_no_match Regexp.union(access_token, code), kept
      assert_equal %w[ created_at email_address id kind updated_at ], EveryArrival.column_names.sort
    end
  end

  private
    def press(from: LANDING_PAGE)
      post every_sign_in_path, params: { from: from }
      assert_response :see_other
    end

    # The browser goes to Every, and from there to where Every sends it.
    def come_back
      get answer_at_every(response.location)
    end

    # The test environment's cache keeps nothing, so there no limiter counts. Each limiter
    # holds the store it was given when its controller was read, so that store is the one
    # to count: for as long as the block runs it counts in a store that keeps what it is given.
    def with_attempts_counted
      counting = ActiveSupport::Cache::MemoryStore.new
      held = Every::CallbacksController.cache_store
      held.define_singleton_method(:increment) { |*arguments, **options| counting.increment(*arguments, **options) }
      yield
    ensure
      held.singleton_class.send(:remove_method, :increment)
    end
end
