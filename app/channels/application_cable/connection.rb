module ApplicationCable
  # A socket is let in as the pages are: by the token a device signed in for, or
  # by a browser's session cookie, either of which says more than the
  # early-access password does. On a site that is its owner's alone only its
  # owner's sign-ins are let in, and a browser's needs the password as well
  # (Authentication, EarlyAccessGate). It is known by its session as well as its
  # user, so that a sign-in that ends hangs up its own sockets and no other's
  # (Session#hang_up).
  class Connection < ActionCable::Connection::Base
    identified_by :current_user, :current_session

    def connect
      set_current_session || reject_unauthorized_connection
      send_at_once
    end

    private
      # A socket holds back a short message while the one before it is still
      # unanswered by the other end, which waits up to 40 ms to answer: two
      # messages to one station in a row, as every drag sends them, and the
      # second arrives 40 ms late. Web requests do not mind; the stations do.
      # Puma can be told this where it listens, but not through `bin/rails
      # server`, which the image starts it with, so it is said here, socket by
      # socket, of the one Puma handed over.
      def send_at_once
        socket = request.env["puma.socket"]
        socket = socket.to_io if socket.respond_to?(:to_io)
        socket.setsockopt(Socket::IPPROTO_TCP, Socket::TCP_NODELAY, 1) if socket.is_a?(TCPSocket)
      rescue SystemCallError => error
        logger.error "Could not ask a socket to send at once: #{error.class}"
      end

      # A socket starts no session of its own, not in development either: the page
      # that opens it has one already, and each reconnect would leave another row.
      def set_current_session
        if session = admitted(find_session_by_token || find_session_by_cookie)
          self.current_session = session
          self.current_user = session.user
        end
      end

      # A site that is its owner's alone lets in no other account's sign-in, as
      # its pages resume none (Authentication).
      def admitted(session)
        session unless session && owner_only? && !session.user.owner?
      end

      # The desktop app keeps no cookie and has no page to give the early-access
      # password on. Its token says more than the password does.
      def find_session_by_token
        token, _options = ActionController::HttpAuthentication::Token.token_and_options(request)
        Session.for_device(token) if token
      end

      # A site that is its owner's alone keeps the early-access password in
      # front of the sign-in, so there a browser's socket needs the pass as well.
      def find_session_by_cookie
        Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id] && (!owner_only? || early_access?)
      end

      def early_access?
        !EarlyAccess.required? || EarlyAccess.pass?(cookies.signed[:early_access])
      end

      def owner_only?
        Rails.configuration.x.owner_only.present?
      end
  end
end
