require "test_helper"
require "socket"

# The desktop app's page is served from app://ambient-live and opens its socket
# to /cable itself, so that is the Origin its handshake names
# (config/initializers/action_cable.rb). The rule is applied before a
# connection's own `connect`, where the connection tests never come, so the
# handshakes here are whole ones: through the app, over a socket of the test's own.
class CableOriginTest < ActiveSupport::TestCase
  DESKTOP_APP = "app://ambient-live"

  setup do
    @session = users(:owner).sessions.create!
    @ours, @theirs = UNIXSocket.pair
  end

  teardown do
    [ @ours, @theirs ].each { |socket| socket.close unless socket.closed? }
  end

  test "the desktop app's page is welcomed with its device token" do
    status = handshake origin: DESKTOP_APP, token: @session.device_token

    assert_equal(-1, status)
    assert_equal({ "type" => "welcome" }, first_frame)
  end

  test "the desktop app's page with no token is closed as unauthorized" do
    status = handshake origin: DESKTOP_APP

    assert_equal(-1, status)
    assert_equal({ "type" => "disconnect", "reason" => "unauthorized", "reconnect" => false }, first_frame)
  end

  test "a page of this site is welcomed as before" do
    status = handshake origin: "http://www.example.com", token: @session.device_token

    assert_equal(-1, status)
    assert_equal({ "type" => "welcome" }, first_frame)
  end

  test "a page of any other origin gets no socket, whatever it sends" do
    [ "https://elsewhere.example", "app://elsewhere", "app://ambient-live.elsewhere.example", "null" ].each do |origin|
      status = handshake origin:, token: @session.device_token

      assert_equal 404, status, "expected #{origin} to be refused"
      assert_nil @ours.wait_readable(0), "expected nothing to be written for #{origin}"
    end
  end

  private
    # A browser's request for a socket at /cable. Answers the status the app gives it:
    # -1 for a socket it took, which it then writes on by itself. The answer's body is
    # closed, as a web server closes it: that is what ends the request for Rails, and a
    # request left open here would be ended by the next request in this process, in the
    # middle of another test, taking what that test keeps in Current with it.
    def handshake(origin:, token: nil)
      env = Rack::MockRequest.env_for "http://www.example.com/cable",
        "HTTP_HOST" => "www.example.com",
        "HTTP_CONNECTION" => "Upgrade",
        "HTTP_UPGRADE" => "websocket",
        "HTTP_SEC_WEBSOCKET_KEY" => "dGhlIHNhbXBsZSBub25jZQ==",
        "HTTP_SEC_WEBSOCKET_VERSION" => "13",
        "HTTP_SEC_WEBSOCKET_PROTOCOL" => "actioncable-v1-json, actioncable-unsupported",
        "HTTP_ORIGIN" => origin
      env["HTTP_AUTHORIZATION"] = "Bearer #{token}" if token
      env["rack.hijack"] = -> { @theirs }

      status, _headers, body = Rails.application.call(env)
      body.close if body.respond_to?(:close)
      status
    end

    # What the server says first on a socket it took, after its answer to the handshake.
    # Both things it can say here are shorter than the 126 bytes a longer frame's header starts at.
    def first_frame
      written = +""
      deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + 5
      loop do
        answer, frames = written.split("\r\n\r\n", 2)
        if frames && frames.bytesize >= 2 && frames.bytesize >= 2 + frames.getbyte(1)
          assert_match %r{\AHTTP/1.1 101 }, answer
          return JSON.parse(frames.byteslice(2, frames.getbyte(1)))
        end
        wait = deadline - Process.clock_gettime(Process::CLOCK_MONOTONIC)
        flunk "the server said nothing on the socket: #{written.inspect}" unless wait > 0 && @ours.wait_readable(wait)
        written << @ours.readpartial(4096)
      end
    end
end
