require "test_helper"

class AccountInvitationsControllerTest < ActionDispatch::IntegrationTest
  OWNER_ONLY = "Only the site's owner makes invitations."

  setup do
    @owner = User.owner
    sign_in_as @owner
  end

  test "create makes an invitation and answers with its address, which the list never carries" do
    https!

    assert_difference -> { AccountInvitation.count }, +1 do
      post account_invitations_path, params: { email_address: " Friend@Example.com" }, as: :json
    end

    assert_response :created
    invitation = AccountInvitation.sole
    made = response.parsed_body
    assert_equal %w[ address email_address expires_at id state ], made.keys.sort
    assert_equal [ invitation.id, "friend@example.com", "waiting" ], made.values_at("id", "email_address", "state")
    assert_in_delta 1.week.from_now, Time.zone.parse(made["expires_at"]), 1.minute

    site, token = made["address"].split("#")
    assert_equal "https://www.example.com/join", site
    assert_equal invitation, AccountInvitation.live(token)

    get account_invitations_path

    assert_response :success
    assert_equal({ "invitations" => [ made.except("address") ] }, response.parsed_body)
    assert_no_match token, response.body
  end

  test "create for an address that has an account is refused in a sentence, and makes none" do
    assert_no_difference -> { AccountInvitation.count } do
      post account_invitations_path, params: { email_address: "Other@example.com" }, as: :json
    end

    assert_response :unprocessable_entity
    assert_equal({ "error" => "That address has an account already, so it gets no invitation." }, response.parsed_body)
  end

  test "create for what is no address is refused in a sentence" do
    [ "nobody", "", nil, 5, [ "friend@example.com" ], { address: "friend@example.com" } ].each do |given|
      assert_no_difference -> { AccountInvitation.count } do
        post account_invitations_path, params: { email_address: given }, as: :json
      end

      assert_response :unprocessable_entity, "expected #{given.inspect} to be refused"
      assert_equal({ "error" => "That does not look like an email address." }, response.parsed_body)
    end
  end

  test "index lists the invitations newest first, each with its state, and an accepted one with the account's name" do
    accepted = AccountInvitation.make("accepted@example.com")
    accepted.accept(name: "Friend", password: "a long password")
    expired = AccountInvitation.make("expired@example.com")
    waiting = AccountInvitation.make("waiting@example.com")
    expired.update_columns(expires_at: 1.minute.ago, created_at: 1.hour.from_now)
    waiting.update_columns(created_at: 2.hours.from_now)

    get account_invitations_path

    assert_response :success
    assert_equal [
      { "id" => waiting.id, "email_address" => "waiting@example.com", "state" => "waiting", "expires_at" => waiting.expires_at.as_json },
      { "id" => expired.id, "email_address" => "expired@example.com", "state" => "expired", "expires_at" => expired.reload.expires_at.as_json },
      { "id" => accepted.id, "email_address" => "accepted@example.com", "state" => "accepted", "expires_at" => accepted.expires_at.as_json, "name" => "Friend" }
    ], response.parsed_body["invitations"]
  end

  test "destroy cancels an invitation that waits, and its address opens nothing after" do
    invitation = AccountInvitation.make("friend@example.com")

    assert_difference -> { AccountInvitation.count }, -1 do
      delete account_invitation_path(invitation)
    end

    assert_response :no_content
    assert_nil AccountInvitation.live(invitation.token)
  end

  test "destroy says so when no invitation waits there: one that was accepted stays, and one that is gone is gone" do
    accepted = AccountInvitation.make("friend@example.com")
    accepted.accept(name: "Friend", password: "a long password")

    assert_no_difference -> { AccountInvitation.count } do
      [ accepted.id, accepted.id + 1 ].each do |id|
        delete account_invitation_path(id)

        assert_response :not_found
        assert_equal({ "error" => "No invitation waits there any more." }, response.parsed_body)
      end
    end
  end

  test "an account that is not the site's owner is refused in a sentence, whatever it asks" do
    invitation = AccountInvitation.make("friend@example.com")
    sign_in_as users(:other)

    assert_no_difference -> { AccountInvitation.count } do
      [
        -> { get account_invitations_path },
        -> { post account_invitations_path, params: { email_address: "another@example.com" }, as: :json },
        -> { delete account_invitation_path(invitation) }
      ].each do |ask|
        ask.call

        assert_response :forbidden
        assert_equal({ "error" => OWNER_ONLY }, response.parsed_body)
      end
    end
  end

  test "every action answers 401 in JSON when signed out" do
    invitation = AccountInvitation.make("friend@example.com")
    sign_out

    assert_no_difference -> { AccountInvitation.count } do
      [
        -> { get account_invitations_path },
        -> { post account_invitations_path, params: { email_address: "another@example.com" }, as: :json },
        -> { delete account_invitation_path(invitation) }
      ].each do |ask|
        ask.call

        assert_response :unauthorized
        assert_equal({ "error" => "Sign in to make invitations." }, response.parsed_body)
      end
    end
  end

  test "where the site is its owner's alone, no invitation is made, listed or cancelled, and the owner is told why" do
    invitation = AccountInvitation.make("friend@example.com")

    with_owner_only do
      assert_no_difference -> { AccountInvitation.count } do
        [
          -> { post account_invitations_path, params: { email_address: "another@example.com" }, as: :json },
          -> { get account_invitations_path },
          -> { delete account_invitation_path(invitation) }
        ].each do |ask|
          ask.call

          assert_response :forbidden
          assert_equal({ "error" => "This site is set to be its owner's alone, so there are no invitations here." }, response.parsed_body)
        end
      end
    end
  end

  test "create answers in JSON when the page's CSRF token has gone stale, and makes none" do
    with_forgery_protection do
      assert_no_difference -> { AccountInvitation.count } do
        post account_invitations_path, params: { email_address: "friend@example.com" }, as: :json
      end

      assert_response :unprocessable_entity
      assert_equal "This page is out of date. Reload it and try again.", response.parsed_body["error"]
    end
  end

  test "the desktop app makes, lists and cancels with the owner's device token" do
    sign_out
    bearer = { "Authorization" => "Bearer #{@owner.sessions.create!.device_token}" }

    with_forgery_protection do
      post account_invitations_path, params: { email_address: "friend@example.com" }, headers: bearer, as: :json
      assert_response :created

      get account_invitations_path, headers: bearer
      assert_equal [ "friend@example.com" ], response.parsed_body["invitations"].pluck("email_address")

      delete account_invitation_path(AccountInvitation.sole), headers: bearer
      assert_response :no_content
      assert_equal 0, AccountInvitation.count
    end
  end

  # The whole of what Rails writes down for the request, at the level the tests log at (debug,
  # so the SQL and its values too).
  test "the invitation's address is not written to the log, and neither is its token" do
    written = StringIO.new
    listening = ActiveSupport::Logger.new(written)
    Rails.logger.broadcast_to listening

    begin
      post account_invitations_path, params: { email_address: "friend@example.com" }, as: :json
      assert_response :created
    ensure
      Rails.logger.stop_broadcasting_to listening
    end

    token = response.parsed_body["address"].split("#").last
    assert_match "/invitations", written.string, "the log was not being read: this would pass for the wrong reason"
    assert_no_match token, written.string
    assert_no_match "/join", written.string
  end

  private
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
