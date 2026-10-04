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
end

ActiveSupport.on_load(:action_dispatch_integration_test) do
  include SessionTestHelper
end

# A socket is let in by the same flags. Its tests write their cookies themselves:
# a connection has no response for sign_in_as to take one from.
ActiveSupport.on_load(:action_cable_connection_test_case) do
  include SessionTestHelper
end
