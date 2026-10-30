module SessionTestHelper
  def sign_in_as(user)
    Current.session = user.sessions.create!

    ActionDispatch::TestRequest.create.cookie_jar.tap do |cookie_jar|
      cookie_jar.signed[:session_id] = Current.session.id
      cookies["session_id"] = cookie_jar[:session_id]
    end
  end

  def sign_out
    Current.session&.destroy!
    cookies.delete("session_id")
  end

  # The initial page JSON lives in a script element (see
  # config.use_script_element_for_initial_page in the inertia initializer).
  def inertia_props
    JSON.parse(Nokogiri::HTML(response.body).at_css("script[type='application/json'][data-page]").text)
  end

  # Only config/environments/development.rb enables auto-login, so exercising it here
  # means flipping the same config flag the concern reads.
  def with_auto_login
    previous = Rails.configuration.x.auto_login
    Rails.configuration.x.auto_login = true
    yield
  ensure
    Rails.configuration.x.auto_login = previous
  end

  # The login page in front of everything, as AMBIENT_OWNER_ONLY=true sets it.
  def with_owner_only
    previous = Rails.configuration.x.owner_only
    Rails.configuration.x.owner_only = true
    yield
  ensure
    Rails.configuration.x.owner_only = previous
  end

  # One password in front of everything, as EARLY_ACCESS_PASSWORD sets it.
  def with_early_access(password = "let me in")
    previous = Rails.configuration.x.early_access_password
    Rails.configuration.x.early_access_password = password
    yield
  ensure
    Rails.configuration.x.early_access_password = previous
  end

  # A browser that gave the early access password on an earlier visit: it has what it was
  # handed for that, and nothing else of the site's. Called inside `with_early_access`.
  def let_in_by_early_access
    ActionDispatch::TestRequest.create.cookie_jar.tap do |cookie_jar|
      cookie_jar.signed[:early_access] = EarlyAccess.pass
      cookies["early_access"] = cookie_jar[:early_access]
    end
  end

  # The Mac app handed to anyone while the site is in early access, as MAC_APP_FOR_ANYONE=true sets it.
  def with_mac_app_for_anyone
    previous = Rails.configuration.x.mac_app_for_anyone
    Rails.configuration.x.mac_app_for_anyone = true
    yield
  ensure
    Rails.configuration.x.mac_app_for_anyone = previous
  end

  # What the instrument turns away as too old for it, by what each calls itself. The last is
  # no browser: it is what Messages reads a link with to make its preview, and it is taken
  # for a Safari of 2015.
  TOO_OLD_FOR_THE_INSTRUMENT = {
    "Safari 16.4 on a Mac" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.4 Safari/605.1.15",
    "Safari on an iPhone with iOS 16" => "Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1",
    "Chrome 100" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/100.0.4896.127 Safari/537.36",
    "Firefox 115" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:109.0) Gecko/20100101 Firefox/115.0",
    "the preview in Messages" => "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_11_1) AppleWebKit/601.2.4 (KHTML, like Gecko) Version/9.0.1 Safari/601.2.4 facebookexternalhit/1.1 Facebot Twitterbot/1.0"
  }.freeze
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include SessionTestHelper
end

# A socket is let in by the same flags. Its tests write their cookies themselves:
# a connection has no response for sign_in_as to take one from.
ActiveSupport.on_load(:action_cable_connection_test_case) do
  include SessionTestHelper
end
