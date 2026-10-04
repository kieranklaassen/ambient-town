require "test_helper"

class AgentTest < ActiveSupport::TestCase
  # Made up: nothing here reaches Anthropic.
  OWN_KEY = "sk-ant-api03-made-up-for-the-tests-0001"

  test "is unavailable until the model's provider has a key" do
    assert_not agent.available?
    assert_match "Set ANTHROPIC_API_KEY", assert_raises(Agent::Unavailable) { agent.chat }.message

    with_ruby_llm(anthropic_api_key: "test-key") do
      assert agent.available?
      assert_equal "claude-sonnet-5-5", agent.chat.model.id
    end
  end

  test "follows the model to its provider" do
    with_agent_model("gpt-5.6") do
      with_ruby_llm(anthropic_api_key: "test-key") do
        assert_not agent.available?
        assert_match "Set OPENAI_API_KEY", assert_raises(Agent::Unavailable) { agent.chat }.message
      end

      with_ruby_llm(openai_api_key: "test-key") do
        assert agent.available?
        assert_equal "openai", agent.chat.provider.slug
      end
    end
  end

  test "places a model RubyLLM does not list by its family name" do
    with_agent_model("claude-next") do
      with_ruby_llm(anthropic_api_key: "test-key") do
        assert agent.available?
        assert_equal "claude-next", agent.chat.model.id
        assert_equal "anthropic", agent.chat.provider.slug
      end
    end

    with_agent_model("gpt-next") do
      assert_match "Set OPENAI_API_KEY", assert_raises(Agent::Unavailable) { agent.chat }.message
    end
  end

  test "needs to be told the provider of a model whose name does not give it away" do
    with_ruby_llm(anthropic_api_key: "test-key") do
      with_agent_model("mystery-1") do
        assert_not agent.available?
        assert_match "Set AMBIENT_LIVE_AGENT_PROVIDER", assert_raises(Agent::Unavailable) { agent.chat }.message
      end

      with_agent_model("mystery-1", provider: "anthropic") do
        assert agent.available?
        assert_equal "mystery-1", agent.chat.model.id
      end

      with_agent_model("mystery-1", provider: "nobody") do
        assert_not agent.available?
      end
    end
  end

  test "redacts the provider's key from what it is given" do
    with_ruby_llm(anthropic_api_key: "sk-ant-secret") do
      assert_equal "invalid x-api-key [key]", agent.redact("invalid x-api-key sk-ant-secret")
    end
  end

  test "an account's own key makes the agent available to that account and to no other" do
    Agent::Key.keep(user: users(:owner), api_key: OWN_KEY)

    assert agent(users(:owner)).available?
    assert_equal "account", agent(users(:owner)).source
    assert_not agent(users(:other)).available?
    assert_not agent.available?
    assert_nil agent(users(:other)).source
  end

  test "asks with the account's own key before the server's, and leaves the server's settings as they were" do
    Agent::Key.keep(user: users(:owner), api_key: OWN_KEY)

    with_fake_anthropic(api_key: "the-servers-key") do |fake|
      fake.reply_with FakeAnthropic.text("Hello."), FakeAnthropic.text("Hello.")

      agent(users(:owner)).chat.ask("hi")
      assert_equal OWN_KEY, fake.api_keys.last
      assert_equal "account", agent(users(:owner)).source

      agent(users(:other)).chat.ask("hi")
      assert_equal "the-servers-key", fake.api_keys.last
      assert_equal "server", agent(users(:other)).source
      assert_equal "the-servers-key", RubyLLM.config.anthropic_api_key
    end
  end

  test "says what the page may know of the key: whose it is and how the account's own ends" do
    assert_equal({ available: false, model: "claude-sonnet-5-5", key: { source: nil, hint: nil } }, agent(users(:owner)).summary)

    with_ruby_llm(anthropic_api_key: "the-servers-key") do
      assert_equal({ available: true, model: "claude-sonnet-5-5", key: { source: "server", hint: nil } }, agent(users(:owner)).summary)

      Agent::Key.keep(user: users(:owner), api_key: OWN_KEY)
      assert_equal({ available: true, model: "claude-sonnet-5-5", key: { source: "account", hint: "…0001" } }, agent(users(:owner)).summary)
      assert_no_match OWN_KEY, agent(users(:owner)).summary.to_json
    end
  end

  test "tells a signed-in person they can put in a key of their own, and whoever runs the server what to set" do
    assert_match "Put in one of your own under Agent key in Settings, or set ANTHROPIC_API_KEY",
      assert_raises(Agent::Unavailable) { agent(users(:owner)).chat }.message
  end

  test "an account's key is Anthropic's, so it does not count for another provider's model" do
    Agent::Key.keep(user: users(:owner), api_key: OWN_KEY)

    with_agent_model("gpt-5.6") do
      assert_not agent(users(:owner)).available?
      assert_not agent(users(:owner)).takes_own_key?
      assert_nil agent(users(:owner)).summary[:key]
      assert_equal "The agent has no API key. Set OPENAI_API_KEY in the server's environment and restart it.",
        assert_raises(Agent::Unavailable) { agent(users(:owner)).chat }.message
    end
  end

  test "a key encrypted under a secret the server no longer has counts as none, and is said to need putting in again" do
    Agent::Key.keep(user: users(:owner), api_key: OWN_KEY)
    Agent::Key.where(user: users(:owner)).update_all("api_key = 'unreadable'")

    assert_not agent(users(:owner)).available?
    assert_equal({ source: nil, hint: "…0001", unreadable: true }, agent(users(:owner)).summary[:key])
    assert_match "can no longer be read", assert_raises(Agent::Unavailable) { agent(users(:owner)).chat }.message

    with_fake_anthropic(api_key: "the-servers-key") do |fake|
      fake.reply_with FakeAnthropic.text("Hello.")

      assert_equal({ source: "server", hint: "…0001", unreadable: true }, agent(users(:owner)).summary[:key])
      agent(users(:owner)).chat.ask("hi")
      assert_equal "the-servers-key", fake.api_keys.last
    end
  end

  test "says what the person can do when Anthropic turns their account's own key away, and only then" do
    refused = RubyLLM::UnauthorizedError.new("invalid x-api-key #{OWN_KEY}")

    with_ruby_llm(anthropic_api_key: "sk-ant-secret") do
      # Nobody's own key: the provider's words, without the server's.
      assert_equal "The model provider could not answer: invalid x-api-key [key]",
        agent(users(:owner)).could_not_answer(RubyLLM::UnauthorizedError.new("invalid x-api-key sk-ant-secret"))

      Agent::Key.keep(user: users(:owner), api_key: OWN_KEY)

      assert_equal Agent::Access::OWN_KEY_REFUSED, agent(users(:owner)).could_not_answer(refused)
      # Any other refusal is the provider's to explain, and still without the key.
      assert_equal "The model provider could not answer: [key] may not do that",
        agent(users(:owner)).could_not_answer(RubyLLM::BadRequestError.new("#{OWN_KEY} may not do that"))
      # Signed out, the server's key was the one asked with, so it is the server's to mend.
      assert_equal "The model provider could not answer: invalid x-api-key [key]",
        agent.could_not_answer(RubyLLM::UnauthorizedError.new("invalid x-api-key sk-ant-secret"))
    end
  end

  test "redacts the account's own key as it does the server's" do
    Agent::Key.keep(user: users(:owner), api_key: OWN_KEY)

    with_ruby_llm(anthropic_api_key: "sk-ant-secret") do
      assert_equal "tried [key] then [key]", agent(users(:owner)).redact("tried #{OWN_KEY} then sk-ant-secret")
    end
  end

  private
    # The way to the model for `user`, asked for anew: what it answers changes with the key.
    def agent(user = nil)
      Agent.for(user)
    end
end
