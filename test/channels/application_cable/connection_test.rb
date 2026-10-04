require "test_helper"

module ApplicationCable
  class ConnectionTest < ActionCable::Connection::TestCase
    include ActionCable::TestHelper

    setup do
      @user = users(:owner)
      @session = @user.sessions.create!
    end

    test "a session cookie connects as that session and its user while no early-access password is set" do
      cookies.signed[:session_id] = @session.id

      connect

      assert_equal @user, connection.current_user
      assert_equal @session, connection.current_session
    end

    test "a session cookie without the early-access pass is rejected while a password is set" do
      cookies.signed[:session_id] = @session.id

      with_early_access do
        assert_reject_connection { connect }

        cookies.signed[:early_access] = "not the pass"
        assert_reject_connection { connect }
      end
    end

    test "a session cookie with the early-access pass connects while a password is set" do
      with_early_access do
        cookies.signed[:session_id] = @session.id
        cookies.signed[:early_access] = EarlyAccess.pass

        connect

        assert_equal @session, connection.current_session
      end
    end

    test "a device token connects with no cookie and no early-access pass" do
      with_early_access do
        connect headers: bearer(@session.device_token)

        assert_equal @user, connection.current_user
        assert_equal @session, connection.current_session
      end
    end

    test "a token that names no session is rejected" do
      assert_reject_connection { connect headers: bearer("not a token") }

      token = @session.device_token
      @session.destroy!

      assert_reject_connection { connect headers: bearer(token) }
    end

    test "a cookie for a session that was destroyed is rejected" do
      cookies.signed[:session_id] = @session.id
      @session.destroy!

      assert_reject_connection { connect }
    end

    test "destroying a session hangs up the sockets it opened and no other's" do
      another = @user.sessions.create!
      someone_elses = users(:other).sessions.create!
      mine, theirs, elsewhere = [ @session, another, someone_elses ].map { |session| sockets_of(session) }

      @session.destroy!

      assert_broadcast_on mine, type: "disconnect", reconnect: true
      assert_no_broadcasts theirs
      assert_no_broadcasts elsewhere
    end

    private
      def bearer(token)
        { "Authorization" => "Bearer #{token}" }
      end

      # What every socket a session opened listens on to be told to hang up.
      def sockets_of(session)
        cookies.signed[:session_id] = session.id
        connect

        "action_cable/#{connection.connection_identifier}"
      end
  end
end
