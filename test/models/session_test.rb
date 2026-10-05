require "test_helper"

class SessionTest < ActiveSupport::TestCase
  include ActionCable::TestHelper

  test "a session is destroyed all the same when hanging up its sockets fails" do
    session = users(:owner).sessions.create!
    tried = 0
    pubsub_adapter.define_singleton_method(:broadcast) do |*|
      tried += 1
      raise "the cable database is locked"
    end

    assert_nothing_raised { session.destroy! }

    assert_equal 1, tried
    assert_not Session.exists?(session.id)
  end
end
