require "test_helper"

class InviteRequestTest < ActiveSupport::TestCase
  test "an address is kept trimmed and in lower case" do
    assert_equal "someone@example.com", InviteRequest.ask("  Someone@Example.COM ").email_address
  end

  test "asking twice finds the first request" do
    first = InviteRequest.ask("someone@example.com")

    assert_no_difference -> { InviteRequest.count } do
      assert_equal first, InviteRequest.ask("Someone@example.com")
    end
  end

  test "what is not an address is not kept" do
    [ nil, "", "nobody", "no body@example.com", "#{"a" * 250}@example.com" ].each do |not_an_address|
      request = InviteRequest.ask(not_an_address)

      assert_not request.persisted?, not_an_address.inspect
      assert request.errors[:email_address].any?
    end
  end

  test "the list is read oldest first, a day and an address to a line" do
    later = InviteRequest.create!(email_address: "later@example.com", created_at: Time.utc(2026, 10, 6, 9))
    sooner = InviteRequest.create!(email_address: "sooner@example.com", created_at: Time.utc(2026, 10, 5, 23, 59))

    assert_equal [ sooner, later ], InviteRequest.oldest_first.to_a
    assert_equal "2026-10-05 sooner@example.com", sooner.to_s
  end
end
