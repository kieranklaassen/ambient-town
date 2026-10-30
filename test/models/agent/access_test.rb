require "test_helper"

class Agent::AccessTest < ActiveSupport::TestCase
  # Made up: nothing here reaches Anthropic.
  OWN_KEY = "sk-ant-api03-made-up-for-the-tests-0001"
  OWNERS_ALONE = "The server's API key is its owner's alone. Put in one of your own under Agent key in Settings."

  test "the server's key answers the site's owner" do
    with_fake_anthropic(api_key: "the-servers-key") do |fake|
      fake.reply_with FakeAnthropic.text("Hello.")
      access = Agent.for(User.owner)

      assert access.available?
      assert_equal "server", access.source
      access.chat.ask("hi")
      assert_equal [ "the-servers-key" ], fake.api_keys
    end
  end

  test "the server's key does not answer another account, which is told where to put one of its own" do
    with_fake_anthropic(api_key: "the-servers-key") do |fake|
      access = Agent.for(users(:other))

      assert_not access.available?
      assert_nil access.source
      assert_equal({ source: nil, hint: nil }, access.summary[:key])
      assert_equal OWNERS_ALONE, assert_raises(Agent::Unavailable) { access.chat }.message
      assert_empty fake.requests
    end
  end

  test "another account is told the same on a server that has no key" do
    assert_equal OWNERS_ALONE, assert_raises(Agent::Unavailable) { Agent.for(users(:other)).chat }.message
  end

  test "another account that keeps a key of its own is answered with it" do
    Agent::Key.keep(user: users(:other), api_key: OWN_KEY)

    with_fake_anthropic(api_key: "the-servers-key") do |fake|
      fake.reply_with FakeAnthropic.text("Hello.")
      access = Agent.for(users(:other))

      assert access.available?
      assert_equal "account", access.source
      access.chat.ask("hi")
      assert_equal [ OWN_KEY ], fake.api_keys
    end
  end

  test "another account is not sent to Settings where the model takes no key of its own" do
    with_agent_model("mystery-1", provider: "openai") do
      with_ruby_llm(openai_api_key: "the-servers-key") do
        assert_not Agent.for(users(:other)).available?
        assert_equal "The server's API key is its owner's alone, and the agent's model here, mystery-1, takes no key of your own.",
          assert_raises(Agent::Unavailable) { Agent.for(users(:other)).chat }.message
        assert Agent.for(User.owner).available?
      end
    end
  end
end
