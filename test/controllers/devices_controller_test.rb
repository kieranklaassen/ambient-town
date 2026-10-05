require "test_helper"

class DevicesControllerTest < ActionDispatch::IntegrationTest
  SCORE = { "id" => "ambient-live", "tracks" => [ { "id" => "synth", "kind" => "instrument" } ], "groups" => [ { "id" => "clips" } ] }.freeze

  setup { @user = users(:owner) }

  test "create signs a device in and hands it a token, with no cookie" do
    assert_difference -> { @user.sessions.count }, +1 do
      post device_path, params: { email_address: @user.email_address, password: "password" }, as: :json
    end

    assert_response :created
    assert_equal({ "email" => @user.email_address, "name" => "Sam", "id" => @user.public_id, "invites" => false }, response.parsed_body["account"])
    assert_equal @user.sessions.last, Session.for_device(response.parsed_body["token"])
    assert_not cookies[:session_id].present?
  end

  test "create says what was wrong and makes no session" do
    assert_no_difference -> { Session.count } do
      post device_path, params: { email_address: @user.email_address, password: "wrong" }, as: :json
    end

    assert_response :unauthorized
    assert_equal "Try another email address or password.", response.parsed_body["error"]
    assert_nil response.parsed_body["token"]
  end

  test "create with an email address or a password left out is a wrong sign-in, not an error of the server's" do
    assert_no_difference -> { Session.count } do
      [ {}, { email_address: @user.email_address }, { password: "password" }, { email_address: [ @user.email_address ], password: "password" } ].each do |given|
        post device_path, params: given, as: :json

        assert_response :unauthorized
        assert_equal "Try another email address or password.", response.parsed_body["error"]
      end
    end
  end

  test "create with a password or an email address that is not text is a wrong sign-in, not an error of the server's" do
    assert_no_difference -> { Session.count } do
      [
        { email_address: @user.email_address, password: 5 },
        { email_address: @user.email_address, password: true },
        { email_address: "nobody@example.com", password: 5 },
        { email_address: 5, password: "password" },
        { email_address: @user.email_address, password: "password\u0000" },
        { email_address: "#{@user.email_address}\u0000", password: "pass\u0000word" }
      ].each do |given|
        post device_path, params: given, as: :json

        assert_response :unauthorized, "expected #{given} to be a wrong sign-in"
        assert_equal "Try another email address or password.", response.parsed_body["error"]
      end
    end
  end

  test "the token stands in for the cookie on everything the account has" do
    token = device_token

    get device_path, headers: bearer(token)
    assert_response :success
    assert_equal({ "account" => { "email" => @user.email_address, "name" => "Sam", "id" => @user.public_id, "invites" => false } }, response.parsed_body)

    post arrangements_path, params: { name: "Dusk", score: SCORE, made: [] }, headers: bearer(token), as: :json
    assert_response :created
    saved = @user.arrangements.sole

    get arrangements_path, headers: bearer(token)
    assert_equal [ saved.id ], response.parsed_body["arrangements"].pluck("id")

    get takes_path, headers: bearer(token)
    assert_equal({ "takes" => [] }, response.parsed_body)
  end

  test "the token passes the forgery check, and a cookie without the page's token still does not" do
    token = device_token

    with_forgery_protection do
      post arrangements_path, params: { name: "Dusk", score: SCORE, made: [] }, headers: bearer(token), as: :json
      assert_response :created

      uid = "0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11"
      post takes_path, params: { uid: uid, audio: fixture_file_upload("tone.wav", "audio/wav") }, headers: bearer(token)
      assert_response :created
      assert_equal [ uid ], @user.takes.pluck(:uid)

      sign_in_as @user
      assert_no_difference -> { Arrangement.count } do
        post arrangements_path, params: { name: "Dawn", score: SCORE, made: [] }, as: :json
      end
      assert_response :unprocessable_entity
      assert_equal "This page is out of date. Reload it and try again.", response.parsed_body["error"]
    end
  end

  test "signing in passes the forgery check with nothing to show for itself" do
    with_forgery_protection do
      post device_path, params: { email_address: @user.email_address, password: "password" }, as: :json
      assert_response :created
    end
  end

  test "a token that was not made here, or was made for something else, is no sign-in" do
    session = @user.sessions.create!

    [ "nonsense", session.signed_id, session.signed_id(purpose: :password_reset), session.id.to_s ].each do |token|
      get arrangements_path, headers: bearer(token)
      assert_response :unauthorized, token
      assert_equal "Sign in to save sessions and open them again.", response.parsed_body["error"]
    end

    with_forgery_protection do
      assert_no_difference -> { Arrangement.count } do
        post arrangements_path, params: { name: "Dusk", score: SCORE, made: [] }, headers: bearer("nonsense"), as: :json
      end
    end
  end

  test "another account's sessions are out of a device's reach" do
    theirs = users(:other).arrangements.create!(name: "Theirs", score: SCORE, made: [])

    get arrangement_path(theirs), headers: bearer(device_token)
    assert_response :not_found
  end

  test "a device reaches a piece that is shared with its account as a browser does, and its opening it is the person's" do
    theirs = users(:other).arrangements.create!(name: "Theirs", score: SCORE, made: [])
    share = PieceShare.share(theirs, @user.email_address)
    token = device_token

    get arrangements_path, headers: bearer(token)
    assert_equal [ [ theirs.id, "Robin", false ] ], response.parsed_body["shared"].map { |piece| piece.values_at("id", "by", "opened") }

    get arrangement_path(theirs), headers: bearer(token)
    assert_response :success
    assert_equal SCORE, response.parsed_body["score"]
    assert_equal({ id: share.id, hint: "o…@example.com", since: share.shared_at.iso8601, opened: true, name: "Sam" }, share.reload.summary)

    with_forgery_protection do
      patch arrangement_path(theirs), params: { score: SCORE.merge("bpm" => 90), made: [], revision: 0 }, headers: bearer(token), as: :json
      assert_response :success
      assert_equal [ "Theirs", 1 ], response.parsed_body.values_at("name", "revision")

      delete mine_arrangement_shares_path(theirs), headers: bearer(token)
      assert_response :no_content
    end

    get arrangement_path(theirs), headers: bearer(token)
    assert_response :forbidden
    assert_equal({ "error" => "This piece is no longer shared with you.", "share" => "ended" }, response.parsed_body)
  end

  test "destroy signs the device out, and its token is no good after" do
    token = device_token

    assert_difference -> { @user.sessions.count }, -1 do
      delete device_path, headers: bearer(token)
    end
    assert_response :no_content

    get device_path, headers: bearer(token)
    assert_response :unauthorized
  end

  test "show and destroy need a sign-in" do
    get device_path
    assert_response :unauthorized

    delete device_path
    assert_response :unauthorized
  end

  test "with the site in early access, a device signs in with the account and never gives the password" do
    with_early_access do
      token = device_token
      assert_response :created

      get device_path, headers: bearer(token)
      assert_response :success

      post arrangements_path, params: { name: "Dusk", score: SCORE, made: [] }, headers: bearer(token), as: :json
      assert_response :created
      assert_not cookies[:early_access].present?
    end
  end

  test "early access still keeps out a device that is not signed in" do
    with_early_access do
      post device_path, params: { email_address: @user.email_address, password: "wrong" }, as: :json
      assert_response :unauthorized

      get device_path, as: :json
      assert_response :forbidden
      assert_equal EarlyAccessGate::LOCKED, response.parsed_body["error"]

      get arrangements_path, as: :json
      assert_response :forbidden
    end
  end

  test "in early access a device whose sign-in has ended is told to sign in again, not asked for the password" do
    with_early_access do
      token = device_token
      delete device_path, headers: bearer(token)
      assert_response :no_content

      [ token, "nonsense" ].each do |ended|
        [ device_path, arrangements_path, root_path ].each do |path|
          get path, headers: bearer(ended)
          assert_response :unauthorized
          assert_equal AccountEndpoint::SIGN_IN, response.parsed_body["error"]
        end
      end
    end
  end

  test "where the site is its owner's alone, a device signs in to its owner's account and no other, and one turned away is told so and makes no session" do
    User.owner.update!(password: "the owner's own")

    with_owner_only do
      assert_no_difference -> { Session.count } do
        post device_path, params: { email_address: @user.email_address, password: "password" }, as: :json
      end
      assert_response :forbidden
      assert_equal({ "error" => Authentication::NO_OTHER_ACCOUNT }, response.parsed_body)

      post device_path, params: { email_address: User::OWNER_EMAIL, password: "the owner's own" }, as: :json
      assert_response :created
      assert_equal User.owner.sessions.sole, Session.for_device(response.parsed_body["token"])
    end
  end

  test "a device that saves with a sign-in that has ended is told to sign in again, not to reload a page" do
    token = device_token
    post arrangements_path, params: { name: "Dusk", score: SCORE, made: [] }, headers: bearer(token), as: :json
    arrangement = @user.arrangements.sole
    delete device_path, headers: bearer(token)

    with_forgery_protection do
      assert_no_changes -> { [ Arrangement.count, arrangement.reload.updated_at, @user.takes.count ] } do
        [
          -> { post arrangements_path, params: { name: "Dawn", score: SCORE, made: [] }, headers: bearer(token), as: :json },
          -> { patch arrangement_path(arrangement), params: { name: "Dusk", score: SCORE, made: [] }, headers: bearer(token), as: :json },
          -> { delete arrangement_path(arrangement), headers: bearer(token), as: :json },
          -> { post takes_path, params: { uid: "0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11", audio: fixture_file_upload("tone.wav", "audio/wav") }, headers: bearer(token) },
          -> { post sound_files_path, params: { audio: fixture_file_upload("tone.wav", "audio/wav") }, headers: bearer(token) }
        ].each do |save|
          save.call
          assert_response :unauthorized
          assert_equal AccountEndpoint::SIGN_IN, response.parsed_body["error"]
        end
      end
    end
  end

  test "a new password ends every device's token" do
    token = device_token
    @user.update!(password: "another password")

    get device_path, headers: bearer(token)
    assert_response :unauthorized
    assert_nil Session.for_device(token)
  end

  private
    def device_token
      post device_path, params: { email_address: @user.email_address, password: "password" }, as: :json
      response.parsed_body["token"]
    end

    def bearer(token)
      { "Authorization" => "Bearer #{token}" }
    end

    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
