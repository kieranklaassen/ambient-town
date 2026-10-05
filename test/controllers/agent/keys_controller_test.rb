require "test_helper"

class Agent::KeysControllerTest < ActionDispatch::IntegrationTest
  # Made up: nothing here reaches Anthropic.
  KEY = "sk-ant-api03-made-up-for-the-tests-0001"
  ANOTHER = "sk-ant-api03-made-up-for-the-tests-0002"

  setup do
    @user = users(:owner)
    sign_in_as @user
  end

  test "show says the agent has no key while neither the account nor the server has one" do
    get agent_key_path

    assert_response :success
    assert_equal({ "available" => false, "model" => "claude-sonnet-5-5", "key" => { "source" => nil, "hint" => nil } }, response.parsed_body)
  end

  test "show says when it is the server's key, and nothing of that key" do
    sign_in_as User.owner

    with_ruby_llm(anthropic_api_key: "sk-ant-the-servers-own-key") { get agent_key_path }

    assert_equal({ "available" => true, "model" => "claude-sonnet-5-5", "key" => { "source" => "server", "hint" => nil } }, response.parsed_body)
  end

  test "create keeps the key with the account, encrypted, and answers with how it ends and never the key" do
    assert_difference -> { Agent::Key.count }, +1 do
      post agent_key_path, params: { api_key: KEY }, as: :json
    end

    assert_response :created
    assert_equal({ "available" => true, "model" => "claude-sonnet-5-5", "key" => { "source" => "account", "hint" => "…0001" } }, response.parsed_body)
    assert_no_match "made-up", response.body
    assert_equal KEY, @user.reload.agent_key.api_key
    assert_no_match(/made-up/, Agent::Key.connection.select_value("SELECT api_key FROM agent_keys"))

    get agent_key_path
    assert_equal({ "source" => "account", "hint" => "…0001" }, response.parsed_body["key"])
    assert_no_match "made-up", response.body
  end

  test "create puts another key in the first one's place" do
    post agent_key_path, params: { api_key: KEY }, as: :json

    assert_no_difference -> { Agent::Key.count } do
      post agent_key_path, params: { api_key: " #{ANOTHER}\n" }, as: :json
    end

    assert_response :created
    assert_equal "…0002", response.parsed_body.dig("key", "hint")
    assert_equal ANOTHER, @user.reload.agent_key.api_key
  end

  test "create does not keep a Claude Code login, an admin key or what is no key, and says which it was" do
    {
      "sk-ant-oat01-made-up-for-the-tests-0003" => "That is a Claude Code login, not an API key. It is not used here.",
      "sk-ant-admin01-made-up-for-the-tests-05" => "That is an admin key. It cannot ask a model anything.",
      "hello" => "That is not an Anthropic API key. One starts with sk-ant-.",
      [ KEY ] => "That is not an Anthropic API key. One starts with sk-ant-.",
      { key: KEY } => "That is not an Anthropic API key. One starts with sk-ant-.",
      nil => "That is not an Anthropic API key. One starts with sk-ant-."
    }.each do |given, why|
      assert_no_difference -> { Agent::Key.count } do
        post agent_key_path, params: { api_key: given }, as: :json
      end

      assert_response :unprocessable_entity
      assert_equal({ "error" => why }, response.parsed_body)
    end
  end

  test "create takes no key where the agent's model is another provider's" do
    with_agent_model("gpt-5.6") do
      assert_no_difference -> { Agent::Key.count } do
        post agent_key_path, params: { api_key: KEY }, as: :json
      end

      assert_response :unprocessable_entity
      assert_match "is not Anthropic's", response.parsed_body["error"]

      get agent_key_path
      assert_equal({ "available" => false, "model" => "gpt-5.6", "key" => nil }, response.parsed_body)
    end
  end

  test "destroy has the account forget its key, and the agent is back on the server's" do
    sign_in_as User.owner
    post agent_key_path, params: { api_key: KEY }, as: :json

    with_ruby_llm(anthropic_api_key: "sk-ant-the-servers-own-key") do
      assert_difference -> { Agent::Key.count }, -1 do
        delete agent_key_path
      end

      assert_response :success
      assert_equal({ "available" => true, "model" => "claude-sonnet-5-5", "key" => { "source" => "server", "hint" => nil } }, response.parsed_body)
    end

    delete agent_key_path
    assert_response :success
    assert_equal({ "source" => nil, "hint" => nil }, response.parsed_body["key"])
  end

  test "a key is its account's alone: another account neither sees nor loses it" do
    post agent_key_path, params: { api_key: KEY }, as: :json

    sign_in_as users(:other)
    get agent_key_path
    assert_equal({ "available" => false, "model" => "claude-sonnet-5-5", "key" => { "source" => nil, "hint" => nil } }, response.parsed_body)

    delete agent_key_path
    assert_equal KEY, @user.reload.agent_key.api_key
  end

  test "a key that can no longer be read is said to be, and another takes its place" do
    post agent_key_path, params: { api_key: KEY }, as: :json
    Agent::Key.update_all("api_key = 'unreadable'")

    get agent_key_path
    assert_equal({ "available" => false, "model" => "claude-sonnet-5-5", "key" => { "source" => nil, "hint" => "…0001", "unreadable" => true } }, response.parsed_body)

    post agent_key_path, params: { api_key: ANOTHER }, as: :json
    assert_response :created
    assert_equal({ "source" => "account", "hint" => "…0002" }, response.parsed_body["key"])
  end

  test "every action answers in JSON, not with a redirect to the login page, when signed out" do
    sign_out

    [ -> { get agent_key_path }, -> { post agent_key_path, params: { api_key: KEY }, as: :json }, -> { delete agent_key_path } ].each do |ask|
      ask.call

      assert_response :unauthorized
      assert_equal "Sign in to keep an API key with your account.", response.parsed_body["error"]
    end

    assert_equal 0, Agent::Key.count
  end

  test "create answers in JSON when the page's CSRF token has gone stale" do
    with_forgery_protection do
      assert_no_difference -> { Agent::Key.count } do
        post agent_key_path, params: { api_key: KEY }, as: :json
      end

      assert_response :unprocessable_entity
      assert_match "Reload", response.parsed_body["error"]
    end
  end

  test "the desktop app gives the account a key with its device token, and has it forgotten" do
    sign_out
    token = @user.sessions.create!.device_token

    with_forgery_protection do
      post agent_key_path, params: { api_key: KEY }, headers: bearer(token), as: :json
      assert_response :created
      assert_equal({ "source" => "account", "hint" => "…0001" }, response.parsed_body["key"])

      get agent_key_path, headers: bearer(token)
      assert_equal "…0001", response.parsed_body.dig("key", "hint")

      delete agent_key_path, headers: bearer(token)
      assert_response :success
      assert_nil @user.reload.agent_key
    end
  end

  test "a device whose sign-in has ended is told to sign in again, and nothing is kept" do
    sign_out

    with_forgery_protection do
      post agent_key_path, params: { api_key: KEY }, headers: bearer("nonsense"), as: :json

      assert_response :unauthorized
      assert_equal AccountEndpoint::SIGN_IN, response.parsed_body["error"]
      assert_equal 0, Agent::Key.count
    end
  end

  test "in early access a device reaches its account's key with the token alone, and a visitor reaches nothing" do
    sign_out

    with_early_access do
      token = @user.sessions.create!.device_token
      post agent_key_path, params: { api_key: KEY }, headers: bearer(token), as: :json
      assert_response :created

      post agent_key_path, params: { api_key: ANOTHER }, as: :json
      assert_response :forbidden
      assert_equal KEY, @user.reload.agent_key.api_key
    end
  end

  test "the key is left out of the log" do
    filter = ActiveSupport::ParameterFilter.new(Rails.application.config.filter_parameters)

    assert_equal({ "api_key" => "[FILTERED]" }, filter.filter("api_key" => KEY))
  end

  # No action takes an account from the request: whoever is signed in is the only account there is.
  test "an account named in the request is not the one given a key, shown or made to forget" do
    other = users(:other)
    Agent::Key.keep(user: other, api_key: ANOTHER)

    post agent_key_path, params: { api_key: KEY, user_id: other.id, user: { id: other.id } }, as: :json
    assert_response :created
    assert_equal "…0001", response.parsed_body.dig("key", "hint")
    assert_equal KEY, @user.reload.agent_key.api_key
    assert_equal ANOTHER, other.reload.agent_key.api_key

    get agent_key_path, params: { user_id: other.id }
    assert_equal "…0001", response.parsed_body.dig("key", "hint")

    delete agent_key_path, params: { user_id: other.id }
    assert_response :success
    assert_nil @user.reload.agent_key
    assert_equal ANOTHER, other.reload.agent_key.api_key
  end

  # What a person may paste by mistake in place of the key alone. None is kept, none is used.
  test "create keeps nothing that is a key with something around or inside it, nor Claude Code's own credentials" do
    [
      "sk-ant-api03-made-up-\nfor-the-tests-0001",
      "sk-ant-api03-made-up-for-the-tests-0001\nsk-ant-api03-made-up-for-the-tests-0002",
      "ANTHROPIC_API_KEY=#{KEY}",
      "export ANTHROPIC_API_KEY=#{KEY}",
      "Bearer #{KEY}",
      "\"#{KEY}\"",
      "x-api-key: #{KEY}",
      "{\"claudeAiOauth\":{\"accessToken\":\"sk-ant-oat01-made-up-for-the-tests-0003\",\"refreshToken\":\"sk-ant-ort01-made-up-for-the-tests-0004\"}}"
    ].each do |pasted|
      assert_no_difference -> { Agent::Key.count } do
        post agent_key_path, params: { api_key: pasted }, as: :json
      end

      assert_response :unprocessable_entity, "expected #{pasted.inspect} not to be kept"
      assert_equal "That is not an Anthropic API key. One starts with sk-ant-.", response.parsed_body["error"]
      assert_no_match "made-up", response.body
    end
  end

  # The whole of what Rails writes down for the request, at the level the tests log at (debug,
  # so the SQL and its values too): the parameters, the row written, the answer.
  test "neither a key that is kept nor one that is refused is written to the log" do
    written = StringIO.new
    listening = ActiveSupport::Logger.new(written)
    Rails.logger.broadcast_to listening

    begin
      post agent_key_path, params: { api_key: KEY }, as: :json
      assert_response :created
      post agent_key_path, params: { api_key: "sk-ant-oat01-made-up-for-the-tests-0003" }, as: :json
      assert_response :unprocessable_entity
      get agent_key_path
      delete agent_key_path
    ensure
      Rails.logger.stop_broadcasting_to listening
    end

    assert_match "agent/key", written.string, "the log was not being read: this would pass for the wrong reason"
    assert_no_match "made-up", written.string
  end

  private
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
