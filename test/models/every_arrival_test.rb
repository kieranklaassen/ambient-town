require "test_helper"

class EveryArrivalTest < ActiveSupport::TestCase
  test "an address is kept trimmed and in lower case, with its kind" do
    arrival = EveryArrival.note("  Someone@Example.COM ", "made")

    assert arrival.persisted?
    assert_equal "someone@example.com", arrival.email_address
    assert_equal "made", arrival.kind
  end

  test "the same address noted twice is one entry" do
    first = EveryArrival.note("someone@example.com", "member")

    assert_no_difference -> { EveryArrival.count } do
      assert_equal first, EveryArrival.note("Someone@example.com", "member")
    end
  end

  test "an address the site made an account for stays made when it comes back as a member" do
    made = EveryArrival.note("someone@example.com", "made")
    made.update_columns(created_at: 1.week.ago)

    back = EveryArrival.note("someone@example.com", "member")

    assert_equal made, back
    assert_equal "made", back.kind
    assert_in_delta 1.week.ago, back.created_at, 1.minute
    assert_equal 1, EveryArrival.count
  end

  test "an address that came as a member stays a member when the field is tried with it later" do
    member = EveryArrival.note("someone@example.com", "member")

    assert_equal member, EveryArrival.note("someone@example.com", "made")
    assert_equal "member", member.reload.kind
    assert_equal 1, EveryArrival.count
  end

  test "two plus-addresses of one mailbox are two entries" do
    EveryArrival.note("someone+one@example.com", "made")
    EveryArrival.note("someone+two@example.com", "made")

    assert_equal %w[ someone+one@example.com someone+two@example.com ], EveryArrival.oldest_first.pluck(:email_address)
  end

  test "what is not an address is not kept" do
    [ nil, "", "nobody", "no body@example.com", "#{"a" * 250}@example.com" ].each do |not_an_address|
      arrival = EveryArrival.note(not_an_address, "made")

      assert_not arrival.persisted?, not_an_address.inspect
      assert arrival.errors[:email_address].any?
      assert_nil EveryArrival.address_in(not_an_address)
    end
  end

  test "the address in what was typed is the one the list would keep" do
    assert_equal "someone@example.com", EveryArrival.address_in("  Someone@Example.COM ")
  end

  test "a kind the list does not know is not kept" do
    assert_not EveryArrival.note("someone@example.com", "guest").persisted?
  end

  test "the list is read oldest first, a day, a kind and an address to a line" do
    later = EveryArrival.create!(email_address: "later@example.com", kind: "member", created_at: Time.utc(2026, 10, 6, 9))
    sooner = EveryArrival.create!(email_address: "sooner@example.com", kind: "made", created_at: Time.utc(2026, 10, 5, 23, 59))

    assert_equal [ sooner, later ], EveryArrival.oldest_first.to_a
    assert_equal "2026-10-05 made sooner@example.com", sooner.to_s
    assert_equal "2026-10-06 member later@example.com", later.to_s
  end

  test "the counts tell made from member, and what was made in the last day from what was made before" do
    EveryArrival.create!(email_address: "today@example.com", kind: "made")
    EveryArrival.create!(email_address: "earlier@example.com", kind: "made", created_at: 25.hours.ago)
    EveryArrival.create!(email_address: "member@example.com", kind: "member")

    assert_equal 1, EveryArrival.made_in_the_last_day
    assert_equal "made 2, member 1, made in the last 24 hours 1", EveryArrival.summary
  end
end
