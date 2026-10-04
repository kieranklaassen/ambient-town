require "test_helper"

class Agent::KeyTest < ActiveSupport::TestCase
  # Made up: nothing here reaches Anthropic.
  KEY = "sk-ant-api03-made-up-for-the-tests-0001"
  ANOTHER = "sk-ant-api03-made-up-for-the-tests-0002"

  setup { @user = users(:owner) }

  test "keeps the key where reading the database does not give it away, and says how it ends" do
    key = Agent::Key.keep(user: @user, api_key: KEY)

    assert_predicate key, :persisted?
    assert_no_match(/made-up/, stored.join)
    assert_equal KEY, @user.agent_key.api_key
    assert_equal "…0001", @user.agent_key.hint
  end

  test "takes the key as it was pasted, with the space around it gone" do
    Agent::Key.keep(user: @user, api_key: "  #{KEY}\n")

    assert_equal KEY, @user.agent_key.api_key
  end

  test "an account has one key: another takes its place" do
    Agent::Key.keep(user: @user, api_key: KEY)

    assert_no_difference -> { Agent::Key.count } do
      Agent::Key.keep(user: @user, api_key: ANOTHER)
    end

    assert_equal ANOTHER, @user.agent_key.api_key
    assert_equal "…0002", @user.agent_key.hint
  end

  test "a key is its account's alone" do
    Agent::Key.keep(user: @user, api_key: KEY)
    Agent::Key.keep(user: users(:other), api_key: ANOTHER)

    assert_equal KEY, @user.agent_key.api_key
    assert_equal ANOTHER, users(:other).agent_key.api_key
  end

  test "does not keep a Claude Code login, an admin key or anything that is no key, and says which it was" do
    {
      "sk-ant-oat01-made-up-for-the-tests-0003" => "That is a Claude Code login, not an API key. It is not used here.",
      "sk-ant-ort01-made-up-for-the-tests-0004" => "That is a Claude Code login, not an API key. It is not used here.",
      "sk-ant-admin01-made-up-for-the-tests-05" => "That is an admin key. It cannot ask a model anything.",
      "sk-proj-made-up-for-another-provider" => "That is not an Anthropic API key. One starts with sk-ant-.",
      "sk-ant-api03-with a space" => "That is not an Anthropic API key. One starts with sk-ant-.",
      "sk-ant-api03-#{"x" * 600}" => "That is not an Anthropic API key. One starts with sk-ant-.",
      "" => "That is not an Anthropic API key. One starts with sk-ant-.",
      nil => "That is not an Anthropic API key. One starts with sk-ant-."
    }.each do |given, why|
      key = Agent::Key.keep(user: @user, api_key: given)

      assert_not key.persisted?, "expected #{given.inspect} not to be kept"
      assert_equal [ why ], key.errors[:api_key]
    end

    assert_nil @user.agent_key
  end

  test "what is refused leaves the key the account had" do
    Agent::Key.keep(user: @user, api_key: KEY)
    Agent::Key.keep(user: @user, api_key: "sk-ant-oat01-made-up-for-the-tests-0003")

    assert_equal KEY, @user.agent_key.api_key
  end

  test "is forgotten when asked, and with its account" do
    Agent::Key.keep(user: @user, api_key: KEY)
    Agent::Key.forget(@user)
    assert_nil @user.agent_key
    assert_equal 0, Agent::Key.count

    Agent::Key.keep(user: @user, api_key: KEY)
    @user.destroy!
    assert_equal 0, Agent::Key.count
  end

  test "a key that can no longer be read is replaced without being read" do
    Agent::Key.keep(user: @user, api_key: KEY)
    Agent::Key.where(user: @user).update_all("api_key = 'unreadable'")

    Agent::Key.keep(user: @user, api_key: ANOTHER)

    assert_equal ANOTHER, @user.agent_key.api_key
  end

  test "is not written out with the record" do
    key = Agent::Key.keep(user: @user, api_key: KEY)

    assert_no_match KEY, key.inspect
  end

  # A key the server can no longer read must not stand in the way of deleting the account.
  test "is forgotten with its account even when it can no longer be read" do
    Agent::Key.keep(user: @user, api_key: KEY)
    Agent::Key.where(user: @user).update_all("api_key = 'unreadable'")

    assert_nothing_raised { @user.reload.destroy! }
    assert_equal 0, Agent::Key.count
  end

  test "forgetting a key that can no longer be read does not read it" do
    Agent::Key.keep(user: @user, api_key: KEY)
    Agent::Key.where(user: @user).update_all("api_key = 'unreadable'")

    assert_nothing_raised { Agent::Key.forget(@user) }
    assert_nil @user.agent_key
  end

  private
    def stored
      Agent::Key.connection.select_rows("SELECT api_key FROM agent_keys").flatten
    end
end
