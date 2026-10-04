require "test_helper"

class StationChannelTest < ActionCable::Channel::TestCase
  # The server's clock while these run, and the same moment as a message is stamped with it.
  NOW = Time.utc(2026, 10, 4, 18, 15, 0, 250_000)
  AT = 1_791_137_700_250

  setup do
    @user = users(:owner)
    stub_connection current_user: @user
    travel_to NOW, with_usec: true
  end

  test "subscribing streams the account's line and the station's own" do
    subscribe station: "st-one", sock: "sock-1"

    assert subscription.confirmed?
    assert_has_stream_for @user
    assert_has_stream_for [ @user, "st-one" ]
    assert_equal 2, subscription.streams.size
  end

  test "subscribing with a station id or a socket id that is malformed is rejected, and no station is said to be gone" do
    [
      { sock: "sock-1" },
      { station: "", sock: "sock-1" },
      { station: "st one", sock: "sock-1" },
      { station: "st/one", sock: "sock-1" },
      { station: "st-one\n", sock: "sock-1" },
      { station: "s" * 65, sock: "sock-1" },
      { station: [ "st-one" ], sock: "sock-1" },
      { station: 7, sock: "sock-1" },
      { station: "st-one" },
      { station: "st-one", sock: "sock 1" },
      { station: "st-one", sock: { id: "sock-1" } }
    ].each do |given|
      subscribe given

      assert subscription.rejected?, "expected #{given} to be rejected"
      assert_no_streams
    end

    assert_no_broadcasts @user
  end

  test "a relay that names no station goes to the whole account, stamped by the server whatever the sender says of itself" do
    subscribe station: "st-one", sock: "sock-1"

    perform :relay, body: { kind: "hello", run: "r1" }, from: "st-forged", sock: "sock-forged", at: 5

    assert_broadcast_on @user, from: "st-one", sock: "sock-1", at: AT, body: { kind: "hello", run: "r1" }
    assert_broadcasts @user, 1
    assert_no_broadcasts [ @user, "st-one" ]
  end

  test "a relay to one station reaches only that station's line, and only in the sender's account" do
    subscribe station: "st-one", sock: "sock-1"

    perform :relay, to: "st-two", body: { kind: "here", run: "r1" }

    assert_broadcast_on [ @user, "st-two" ], from: "st-one", sock: "sock-1", at: AT, body: { kind: "here", run: "r1" }
    assert_no_broadcasts @user
    assert_no_broadcasts [ users(:other), "st-two" ]
  end

  test "a relay of exactly four megabytes goes through and one byte more reaches nobody" do
    subscribe station: "st-one", sock: "sock-1"
    room = 4.megabytes - { piece: "" }.to_json.bytesize

    perform :relay, body: { piece: "x" * (room + 1) }
    assert_no_broadcasts @user

    perform :relay, body: { piece: "x" * room }
    assert_broadcasts @user, 1
  end

  test "a relay whose body is not an object, or that names a station no id could be, reaches nobody" do
    subscribe station: "st-one", sock: "sock-1"

    perform :relay
    perform :relay, body: "hello"
    perform :relay, body: [ { kind: "hello" } ]
    perform :relay, to: "st two", body: { kind: "here" }
    perform :relay, to: [ "st-two" ], body: { kind: "here" }

    assert_no_broadcasts @user
    assert_no_broadcasts [ @user, "st two" ]
    assert_no_broadcasts [ @user, [ "st-two" ] ]
  end

  test "unsubscribing tells the account that this station's socket is gone" do
    subscribe station: "st-one", sock: "sock-1"

    unsubscribe

    assert_broadcast_on @user, from: "st-one", sock: "sock-1", at: AT, body: { kind: "gone" }
    assert_broadcasts @user, 1
  end

  test "a relay is all a station can ask for: it cannot say it is gone, or subscribe again" do
    subscribe station: "st-one", sock: "sock-1"

    perform :unsubscribed
    perform :subscribed

    assert_no_broadcasts @user
    assert_equal 2, subscription.streams.size
  end
end
