module ApplicationCable
  # A socket is let in as the pages are: by the token a device signed in for, or
  # by a browser's session cookie where that browser has passed early access
  # (Authentication, EarlyAccessGate). It is known by its session as well as its
  # user, so that a sign-in that ends hangs up its own sockets and no other's
  # (Session#hang_up).
  class Connection < ActionCable::Connection::Base
    identified_by :current_user, :current_session

    def connect
      set_current_session || reject_unauthorized_connection
    end

    private
      # A socket starts no session of its own, not in development either: the page
      # that opens it has one already, and each reconnect would leave another row.
      def set_current_session
        if session = find_session_by_token || find_session_by_cookie
          self.current_session = session
          self.current_user = session.user
        end
      end

      # The desktop app keeps no cookie and has no page to give the early-access
      # password on. Its token says more than the password does.
      def find_session_by_token
        token, _options = ActionController::HttpAuthentication::Token.token_and_options(request)
        Session.for_device(token) if token
      end

      def find_session_by_cookie
        Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id] && early_access?
      end

      def early_access?
        !EarlyAccess.required? || EarlyAccess.pass?(cookies.signed[:early_access])
      end
  end
end
