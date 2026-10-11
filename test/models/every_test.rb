require "test_helper"

class EveryTest < ActiveSupport::TestCase
  include SessionTestHelper

  ALL = { api_key: "key", client_id: "client", client_secret: "secret" }.freeze

  test "with nothing set there is no door and nothing to say about it" do
    with_early_access do
      assert_not Every.configured?
      assert_not Every.door?
      assert_nil Every.fault
    end
  end

  test "with the three settings and a site code the door is on" do
    with_every(**ALL) do
      with_early_access do
        assert Every.configured?
        assert Every.door?
        assert_nil Every.fault
      end
    end
  end

  test "with the three settings and no site code the door is off, and the fault says why" do
    with_every(**ALL) do
      assert Every.configured?
      assert_not Every.door?
      assert_match "EARLY_ACCESS_PASSWORD", Every.fault
    end
  end

  test "on a site that is its owner's alone the door is off" do
    with_every(**ALL) do
      with_early_access do
        with_owner_only do
          assert_not Every.door?
          assert_match "owner's alone", Every.fault
        end
      end
    end
  end

  test "with two of the three settings the door is off and the fault names the missing one" do
    ALL.each_key do |missing|
      with_every(**ALL.merge(missing => nil)) do
        with_early_access do
          assert_not Every.configured?
          assert_not Every.door?
          assert_match "EVERY_#{missing.to_s.upcase}", Every.fault
          (ALL.keys - [ missing ]).each { |set| assert_no_match "EVERY_#{set.to_s.upcase}", Every.fault }
        end
      end
    end
  end

  test "the fault never carries a setting's value" do
    with_every(api_key: "a-real-looking-key", client_id: "client") do
      assert_no_match "a-real-looking-key", Every.fault
    end
  end

  test "Every's own hosts are the default, and another can be named" do
    assert_equal "https://api.every.to", Every.api_base
    assert_equal "https://every.to", Every.site_base

    with_every(api_base: "http://127.0.0.1:4030", site_base: "http://127.0.0.1:4031") do
      assert_equal "http://127.0.0.1:4030", Every.api_base
      assert_equal "http://127.0.0.1:4031", Every.site_base
    end
  end
end
