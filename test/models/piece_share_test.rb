require "test_helper"

class PieceShareTest < ActiveSupport::TestCase
  SCORE = { "id" => "ambient-live", "tracks" => [], "groups" => [ { "id" => "clips" } ] }.freeze

  setup do
    @owner = users(:owner)
    @friend = users(:other)
    @piece = @owner.arrangements.create!(name: "Dusk", score: SCORE)
  end

  test "sharing keeps the address as an account's is kept, and the piece is then among those shared with its account" do
    share = PieceShare.share(@piece, "  Other@Example.com ")

    assert share.persisted?
    assert_equal "other@example.com", share.email_address
    assert_equal [ @piece ], Arrangement.shared_with(@friend).to_a
    assert_equal share, @piece.share_of(@friend)
    assert_equal [ share ], @piece.shares.to_a
    assert_empty Arrangement.shared_with(@owner)
    assert_nil @piece.share_of(@owner)
  end

  test "an address with no account is shared with as any other, and the account made for it later has the piece" do
    assert PieceShare.share(@piece, "later@example.com").persisted?

    later = User.create!(email_address: "later@example.com", name: "Later", password: "a long password")

    assert_equal [ @piece ], Arrangement.shared_with(later).to_a
  end

  test "what is no address and the owner's own address are each refused in a sentence, and make no row" do
    {
      "nobody" => "That does not look like an email address.",
      "" => "That does not look like an email address.",
      " Owner@example.com" => "That is your own address. A piece is shared with someone else."
    }.each do |address, why|
      share = PieceShare.share(@piece, address)

      assert_not share.persisted?, "expected #{address.inspect} to be refused"
      assert_equal [ why ], share.errors[:email_address]
    end

    assert_equal 0, PieceShare.count
  end

  test "a piece is shared with twenty addresses and no more, until a share ends" do
    shares = 20.times.map { |n| PieceShare.share(@piece, "friend#{n}@example.com") }
    assert shares.all?(&:persisted?)

    refused = PieceShare.share(@piece, "other@example.com")
    assert_not refused.persisted?
    assert_equal [ "A piece is shared with 20 addresses at most. End a share to make room for another." ], refused.errors[:email_address]
    assert_equal 20, @piece.shares.count

    # One of the twenty again is no twenty-first.
    assert_equal shares.first, PieceShare.share(@piece, "friend0@example.com")

    shares.last.end!
    assert PieceShare.share(@piece, "other@example.com").persisted?
  end

  test "sharing again with an address the piece is shared with leaves the share as it was" do
    share = PieceShare.share(@piece, "other@example.com")
    share.open_by(@friend)

    again = PieceShare.share(@piece, "Other@example.com")

    assert_equal share, again
    assert_equal @friend.id, again.member_id
    assert_equal share.reload.shared_at, again.shared_at
    assert_equal 1, PieceShare.count
  end

  test "ending a share nobody opened leaves no row, and one that was opened is kept as ended" do
    unopened = PieceShare.share(@piece, "nobody@example.com")
    opened = PieceShare.share(@piece, "other@example.com")
    opened.open_by(@friend)

    unopened.end!
    opened.end!

    assert_equal [ opened ], PieceShare.all.to_a
    assert opened.reload.ended_at
    assert_empty @piece.shares
    assert_empty Arrangement.shared_with(@friend)
    assert_nil @piece.share_of(@friend)
  end

  test "sharing again after an end gives the piece back through the same row, as one not opened yet that stays with the account that opened it" do
    share = PieceShare.share(@piece, "other@example.com")
    share.open_by(@friend)
    share.end!

    again = travel(1.minute) { PieceShare.share(@piece, "other@example.com") }

    assert_equal share.id, again.id
    assert_nil again.ended_at
    assert_nil again.opened_at
    assert_equal @friend.id, again.member_id
    assert_operator again.shared_at, :>, share.shared_at
    assert_equal [ @piece ], Arrangement.shared_with(@friend).to_a
    assert_equal({ id: share.id, hint: "o…@example.com", since: again.shared_at.iso8601, opened: false }, again.summary)
    assert_equal 1, PieceShare.count

    # The account it stayed with opens it again.
    again.open_by(@friend)
    assert again.reload.opened_at
    assert_equal "Robin", again.summary[:name]
  end

  test "a share that was an account's once is kept as ended when it ends again before that account opened it again" do
    share = PieceShare.share(@piece, "other@example.com")
    share.open_by(@friend)
    share.end!
    again = PieceShare.share(@piece, "other@example.com")

    again.end!

    assert_equal [ share ], PieceShare.all.to_a
    assert share.reload.ended_at
    assert_equal [ share ], PieceShare.of(@friend).to_a
    assert_empty Arrangement.shared_with(@friend)
  end

  test "a share taken up again whose account has since changed its address is nobody's until an account with the address opens it" do
    share = PieceShare.share(@piece, "other@example.com")
    share.open_by(@friend)
    share.end!
    @friend.update!(email_address: "moved@example.com")
    later = User.create!(email_address: "other@example.com", name: "Later", password: "a long password")

    again = PieceShare.share(@piece, "other@example.com")

    assert_equal [ share.id, nil, nil ], [ again.id, again.member_id, again.opened_at ]
    assert_empty Arrangement.shared_with(@friend)
    assert_equal [ @piece ], Arrangement.shared_with(later).to_a

    again.open_by(later)
    assert_equal later.id, again.reload.member_id
    assert_equal "Later", again.summary[:name]
  end

  test "a share taken up again whose account is gone is nobody's, and the account made with its address later has the piece" do
    share = PieceShare.share(@piece, "other@example.com")
    share.open_by(@friend)
    share.end!
    @friend.destroy!

    again = PieceShare.share(@piece, "other@example.com")
    later = User.create!(email_address: "other@example.com", name: "Later", password: "a long password")

    assert_equal [ share.id, nil ], [ again.id, again.member_id ]
    assert_equal [ @piece ], Arrangement.shared_with(later).to_a
  end

  test "opening a share binds it to the account, and a later account with the same address reaches nothing through it" do
    share = PieceShare.share(@piece, "other@example.com")
    share.open_by(@friend)
    @friend.update!(email_address: "moved@example.com")
    later = User.create!(email_address: "other@example.com", name: "Later", password: "a long password")

    assert_empty Arrangement.shared_with(later)
    assert_nil @piece.share_of(later)
    assert_equal [ @piece ], Arrangement.shared_with(@friend).to_a

    # The first to open it is the one it stays with.
    share.open_by(later)
    assert_equal @friend.id, share.reload.member_id
  end

  test "a row whose owner is not the piece's owner gives no access" do
    PieceShare.share(@piece, "other@example.com").update_columns(owner_id: @friend.id)

    assert_empty Arrangement.shared_with(@friend)
    assert_nil @piece.share_of(@friend)
    assert_empty @piece.shares
  end

  test "a row made before the piece was gives no access: it was for a piece that had the same id" do
    PieceShare.share(@piece, "other@example.com")
    # Gone without its callbacks, as an earlier build deletes it: the row is left as it was.
    @piece.delete
    later = travel(1.minute) { @owner.arrangements.create!(id: @piece.id, name: "Later", score: SCORE) }

    assert_equal 1, PieceShare.live.where(arrangement_id: later.id).count
    assert_empty Arrangement.shared_with(@friend)
    assert_nil later.share_of(@friend)
    assert_empty later.shares
  end

  test "a share is shown as a hint of its address, and with the person's name once they opened it" do
    share = PieceShare.share(@piece, "other@example.com")

    assert_equal({ id: share.id, hint: "o…@example.com", since: share.shared_at.iso8601, opened: false }, share.summary)

    share.open_by(@friend)

    assert_equal({ id: share.id, hint: "o…@example.com", since: share.shared_at.iso8601, opened: true, name: "Robin" }, share.summary)
  end
end

# Two requests at once are two connections to the database, which a test that runs inside one
# transaction does not have. So these write for real, and take what they wrote away again.
class PieceShareAtOnceTest < ActiveSupport::TestCase
  self.use_transactional_tests = false

  setup { @piece = users(:owner).arrangements.create!(name: "Dusk", score: PieceShareTest::SCORE) }

  teardown do
    PieceShare.delete_all
    Arrangement.delete_all
  end

  test "of two shares of a piece with one address at once, one row is left and both are answered with it" do
    first = nil

    second = while_another_writes -> { first = PieceShare.share(@piece, "other@example.com") } do
      PieceShare.share(@piece, "other@example.com")
    end

    assert first.persisted?
    assert second.persisted?
    assert_equal first, second
    assert_empty second.errors
    assert_equal 1, PieceShare.count
  end

  test "a share made while the twentieth is being made is refused" do
    19.times { |n| PieceShare.share(@piece, "friend#{n}@example.com") }
    twentieth = nil

    refused = while_another_writes -> { twentieth = PieceShare.share(@piece, "friend19@example.com") } do
      PieceShare.share(@piece, "other@example.com")
    end

    assert twentieth.persisted?
    assert_not refused.persisted?
    assert_equal [ "A piece is shared with 20 addresses at most. End a share to make room for another." ], refused.errors[:email_address]
    assert_equal 20, PieceShare.count
  end

  private
    # What the block answers when it is asked while another connection is in the middle of
    # a write: that one has written, and commits only after this one has had time to look.
    def while_another_writes(write)
      written, commit = Queue.new, Queue.new
      writer = Thread.new do
        ActiveRecord::Base.connection_pool.with_connection do
          ActiveRecord::Base.transaction do
            write.call
            written << true
            commit.pop
          end
        end
      ensure
        # A write that failed is waited for no longer: joining the thread below says what went wrong.
        written << true
      end
      written.pop

      asking = Thread.new { ActiveRecord::Base.connection_pool.with_connection { yield } }
      asking.join(0.3)
      commit << true
      writer.join
      asking.value
    end

  test "an account that came by Every does not open a piece shared with its address, which Every's word does not prove" do
    member = User.create!(email_address: "member@example.com", every_user_id: "42", password: SecureRandom.base58(32))
    PieceShare.share(@piece, "member@example.com")

    assert_empty PieceShare.of(member)
    assert_empty Arrangement.shared_with(member)

    # One it opened, as the account it stays with, is its own.
    PieceShare.share(@piece, "elsewhere@example.com").update!(member: member, opened_at: Time.current)
    assert_equal [ @piece ], Arrangement.shared_with(member).to_a
  end
end
