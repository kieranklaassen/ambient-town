module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_authentication
    helper_method :authenticated?
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
    end
  end

  private
    def authenticated?
      resume_session
    end

    def require_authentication
      resume_session || request_authentication
    end

    def resume_session
      Current.session ||= find_session_by_cookie || find_session_by_token || start_auto_login_session
    end

    # The email address and password of a sign-in. One that leaves either out is a wrong sign-in, which
    # the person is told in words: `authenticate_by` raises for a key that is not there. It raises
    # too for one that is not text, as a number in a JSON body is, and bcrypt for a NUL in one: either
    # is no credential, and stands as one left out.
    def credentials
      params.permit(:email_address, :password).with_defaults(email_address: "", password: "")
        .transform_values { |given| given.is_a?(String) && given.exclude?("\0") ? given : "" }
    end

    def find_session_by_cookie
      Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id]
    end

    # The desktop app is no page of this site and keeps no cookie: it signs in
    # at /device and sends the token it was handed there (DevicesController).
    def find_session_by_token
      return @session_by_token if defined?(@session_by_token)

      @session_by_token = authenticate_with_http_token { |token, _options| Session.for_device(token) }
    end

    # Local dev convenience for this single-owner instrument: sign in as the owner so the
    # app opens straight into the live page. Only development sets this config, so the
    # login page stays mandatory in production.
    def auto_login?
      Rails.configuration.x.auto_login.present?
    end

    # The login page stands in front of everything, the instrument included.
    def owner_only?
      Rails.configuration.x.owner_only.present?
    end

    def start_auto_login_session
      start_new_session_for(User.owner) if auto_login?
    end

    # Only a page that was asked for is somewhere to come back to. What was sent (the page's
    # sign-out from a tab whose sign-in had ended, the form Connect posts) has no page at its
    # address: led back there, someone who has just signed in is told the page does not exist.
    def request_authentication
      session[:return_to_after_authenticating] = request.url if request.get? || request.head?
      redirect_to new_session_path
    end

    def after_authentication_url
      session.delete(:return_to_after_authenticating) || root_url
    end

    def start_new_session_for(user)
      user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip).tap do |session|
        Current.session = session
        cookies.signed.permanent[:session_id] = { value: session.id, httponly: true, same_site: :lax }
      end
    end

    def terminate_session
      Current.session.destroy
      cookies.delete(:session_id)
    end
end
