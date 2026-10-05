require "test_helper"

class AccountsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:other)
    sign_in_as @user
  end

  test "update gives the account the name, squished, and answers with the account" do
    patch account_path, params: { name: "  Robin   of the hill " }, as: :json

    assert_response :success
    assert_equal({ "account" => { "email" => "other@example.com", "name" => "Robin of the hill", "id" => @user.public_id, "invites" => false } },
      response.parsed_body)
    assert_equal "Robin of the hill", @user.reload.name
  end

  test "update refuses a name in a sentence, and the account keeps the one it had" do
    {
      "a" * 41 => "A name is 1 to 40 characters.",
      "" => "A name is 1 to 40 characters.",
      "robin@example.com" => "A name has no @ in it.",
      "Robin\nof the hill" => "A name is one line of plain text.",
      [ "Robin of the hill" ] => "A name is 1 to 40 characters.",
      { first: "Robin" } => "A name is 1 to 40 characters.",
      5 => "A name is 1 to 40 characters.",
      nil => "A name is 1 to 40 characters."
    }.each do |given, why|
      patch account_path, params: { name: given }, as: :json

      assert_response :unprocessable_entity, "expected #{given.inspect} to be refused"
      assert_equal({ "error" => why }, response.parsed_body)
      assert_equal "Robin", @user.reload.name
    end
  end

  # The name is all this takes, and the account is whoever is signed in.
  test "update changes the name alone, and of no account the request names" do
    owner = users(:owner)

    assert_no_difference -> { @user.sessions.count } do
      patch account_path, params: { name: "Robin of the hill", email_address: "elsewhere@example.com", password: "another password",
                                    id: owner.id, user_id: owner.id, user: { id: owner.id, name: "Taken" } }, as: :json
    end

    assert_response :success
    assert_equal "other@example.com", @user.reload.email_address
    assert @user.authenticate("password")
    assert_equal "Sam", owner.reload.name
  end

  test "update answers in JSON, not with a redirect to the login page, when signed out" do
    sign_out

    patch account_path, params: { name: "Robin of the hill" }, as: :json

    assert_response :unauthorized
    assert_equal "Sign in to give your account a name.", response.parsed_body["error"]
    assert_equal "Robin", @user.reload.name
  end

  test "the desktop app changes the name with its device token" do
    sign_out
    token = @user.sessions.create!.device_token

    with_forgery_protection do
      patch account_path, params: { name: "Robin of the hill" }, headers: { "Authorization" => "Bearer #{token}" }, as: :json

      assert_response :success
      assert_equal "Robin of the hill", response.parsed_body.dig("account", "name")
      assert_equal "Robin of the hill", @user.reload.name
    end
  end

  test "update answers in JSON when the page's CSRF token has gone stale, and changes nothing" do
    with_forgery_protection do
      patch account_path, params: { name: "Robin of the hill" }, as: :json

      assert_response :unprocessable_entity
      assert_equal "This page is out of date. Reload it and try again.", response.parsed_body["error"]
      assert_equal "Robin", @user.reload.name
    end
  end

  private
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end
end
