require "test_helper"

class AccountInvitationTest < ActiveSupport::TestCase
  PASSWORD_REFUSED = "A password is 10 characters or more, and 72 bytes at most."

  test "making one keeps a digest of its token and never the token, which finds it for a week" do
    invitation = AccountInvitation.make("  Friend@Example.COM ")

    assert invitation.persisted?
    assert_equal "friend@example.com", invitation.email_address
    assert_equal 32, Base64.urlsafe_decode64(invitation.token).bytesize

    stored = AccountInvitation.connection.select_one("SELECT * FROM account_invitations WHERE id = #{invitation.id}")
    stored.each { |column, value| assert_not_includes value.to_s, invitation.token, "#{column} holds the token" }
    assert_nil AccountInvitation.find(invitation.id).token

    assert_equal invitation, AccountInvitation.live(invitation.token)
    travel_to(1.week.from_now - 1.minute) { assert_equal invitation, AccountInvitation.live(invitation.token) }
    travel_to(1.week.from_now + 1.minute) { assert_nil AccountInvitation.live(invitation.token) }
  end

  test "a second one for the same address takes the first one's place, and the expired ones of other addresses go" do
    first = AccountInvitation.make("friend@example.com")
    lapsed = AccountInvitation.make("lapsed@example.com")
    lapsed.update_columns(expires_at: 1.minute.ago)
    waiting = AccountInvitation.make("waiting@example.com")

    second = AccountInvitation.make("Friend@example.com")

    assert_equal [ second ], AccountInvitation.where(email_address: "friend@example.com").to_a
    assert_nil AccountInvitation.live(first.token)
    assert_equal second, AccountInvitation.live(second.token)
    assert_not AccountInvitation.exists?(lapsed.id)
    assert_equal waiting, AccountInvitation.live(waiting.token)
  end

  test "an address that has an account gets none, and is told so" do
    assert_no_difference -> { AccountInvitation.count } do
      invitation = AccountInvitation.make(" Other@example.com")

      assert_not invitation.persisted?
      assert_equal [ "That address has an account already, so it gets no invitation." ], invitation.errors[:email_address]
      assert_nil invitation.token
    end
  end

  test "what is not an address gets none" do
    [ nil, "", "nobody", "no body@example.com" ].each do |not_an_address|
      assert_no_difference -> { AccountInvitation.count } do
        invitation = AccountInvitation.make(not_an_address)

        assert_not invitation.persisted?, not_an_address.inspect
        assert_equal [ "That does not look like an email address." ], invitation.errors[:email_address]
      end
    end
  end

  test "an expired one, an accepted one and a token that was never made each find nothing" do
    expired = AccountInvitation.make("expired@example.com")
    expired.update_columns(expires_at: 1.minute.ago)
    accepted = AccountInvitation.make("accepted@example.com")
    accepted.update_columns(accepted_at: 1.minute.ago)

    assert_nil AccountInvitation.live(expired.token)
    assert_nil AccountInvitation.live(accepted.token)
    assert_nil AccountInvitation.live(SecureRandom.urlsafe_base64(32))
    assert_nil AccountInvitation.live("")
    assert_nil AccountInvitation.live(nil)
  end

  test "says whether it waits, was accepted or expired" do
    invitation = AccountInvitation.make("friend@example.com")

    assert_equal "waiting", invitation.state
    travel_to(8.days.from_now) { assert_equal "expired", invitation.state }

    invitation.accept(name: "Friend", password: "ten chars!")
    travel_to(8.days.from_now) { assert_equal "accepted", invitation.reload.state }
  end

  test "accepting makes the account with the address and the name, once" do
    invitation = AccountInvitation.make("friend@example.com")

    user = nil
    assert_difference -> { User.count }, +1 do
      user = AccountInvitation.live(invitation.token).accept(name: "  Friend   of Sam ", password: "ten chars!")
    end

    assert user.persisted?
    assert_equal "friend@example.com", user.email_address
    assert_equal "Friend of Sam", user.name
    assert_equal user, User.authenticate_by(email_address: "friend@example.com", password: "ten chars!")
    assert_not user.owner?

    invitation.reload
    assert_not_nil invitation.accepted_at
    assert_equal user.id, invitation.user_id

    assert_nil AccountInvitation.live(invitation.token)
    assert_no_difference -> { User.count } do
      assert_nil invitation.accept(name: "Friend again", password: "ten chars!")
    end
  end

  test "two acceptances of one invitation end with one account" do
    token = AccountInvitation.make("friend@example.com").token
    one, another = AccountInvitation.live(token), AccountInvitation.live(token)

    assert_difference -> { User.count }, +1 do
      assert one.accept(name: "Friend", password: "a long password").persisted?
      assert_nil another.accept(name: "Someone else", password: "another password")
    end

    assert_equal "Friend", User.find_by!(email_address: "friend@example.com").name
    assert User.authenticate_by(email_address: "friend@example.com", password: "a long password")
  end

  test "one that was cancelled or ran out after it was looked up makes no account" do
    cancelled = AccountInvitation.live(AccountInvitation.make("cancelled@example.com").token)
    lapsed = AccountInvitation.live(AccountInvitation.make("lapsed@example.com").token)
    AccountInvitation.where(id: cancelled.id).delete_all

    assert_no_difference -> { User.count } do
      assert_nil cancelled.accept(name: "Friend", password: "a long password")
      travel_to(8.days.from_now) { assert_nil lapsed.accept(name: "Friend", password: "a long password") }
    end
  end

  test "an address that got an account since is not given another, and that account is as it was" do
    invitation = AccountInvitation.make("friend@example.com")
    theirs = User.create!(email_address: "friend@example.com", password: "their own password")
    theirs.sessions.create!

    assert_no_difference [ -> { User.count }, -> { theirs.sessions.count } ] do
      assert_nil AccountInvitation.live(invitation.token).accept(name: "Friend", password: "another password")
    end

    assert_equal theirs, User.authenticate_by(email_address: "friend@example.com", password: "their own password")
    assert_nil theirs.reload.name
    assert_nil invitation.reload.user_id
  end

  test "a name or a password that is refused makes no account and leaves the invitation to be accepted" do
    token = AccountInvitation.make("friend@example.com").token

    {
      { name: "Friend", password: "123456789" } => { password: [ PASSWORD_REFUSED ] },
      { name: "Friend", password: "a" * 73 } => { password: [ PASSWORD_REFUSED ] },
      { name: "Friend", password: 1234567890 } => { password: [ PASSWORD_REFUSED ] },
      { name: "Friend", password: "a long pass\0word" } => { password: [ PASSWORD_REFUSED ] },
      { name: "Friend", password: nil } => { password: [ PASSWORD_REFUSED ] },
      { name: "friend@example.com", password: "a long password" } => { name: [ "A name has no @ in it." ] },
      { name: nil, password: "a long password" } => { name: [ "A name is 1 to 40 characters." ] },
      { name: " ", password: "short" } => { name: [ "A name is 1 to 40 characters." ], password: [ PASSWORD_REFUSED ] }
    }.each do |given, why|
      assert_no_difference -> { User.count } do
        user = AccountInvitation.live(token).accept(**given)

        assert_not user.persisted?, "expected #{given.inspect} to be refused"
        assert_equal why, user.errors.to_hash
      end
    end

    assert AccountInvitation.live(token).accept(name: "Friend", password: "a" * 72).persisted?
  end

  test "removing the account leaves its invitation, which names no account any more" do
    invitation = AccountInvitation.make("friend@example.com")
    user = invitation.accept(name: "Friend", password: "a long password")

    user.destroy!

    assert_nil invitation.reload.user_id
    assert_equal "accepted", invitation.state
  end

  test "what the owner is shown of one: its address, its state, when it ends and, once accepted, the account's name" do
    invitation = AccountInvitation.make("friend@example.com")

    assert_equal({ id: invitation.id, email_address: "friend@example.com", state: "waiting", expires_at: invitation.expires_at }, invitation.summary)

    invitation.accept(name: "Friend", password: "a long password")

    assert_equal({ id: invitation.id, email_address: "friend@example.com", state: "accepted", expires_at: invitation.expires_at, name: "Friend" },
      invitation.reload.summary)
    assert_no_match invitation.token, invitation.summary.to_json
  end
end
