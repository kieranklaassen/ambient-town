require "test_helper"

class AgentTest < ActiveSupport::TestCase
  test "is unavailable until the model's provider has a key" do
    assert_not Agent.available?
    assert_match "Set ANTHROPIC_API_KEY", assert_raises(Agent::Unavailable) { Agent.chat }.message

    with_ruby_llm(anthropic_api_key: "test-key") do
      assert Agent.available?
      assert_equal "claude-sonnet-5-5", Agent.chat.model.id
    end
  end

  test "follows the model to its provider" do
    with_agent_model("gpt-5.6") do
      with_ruby_llm(anthropic_api_key: "test-key") do
        assert_not Agent.available?
        assert_match "Set OPENAI_API_KEY", assert_raises(Agent::Unavailable) { Agent.chat }.message
      end

      with_ruby_llm(openai_api_key: "test-key") do
        assert Agent.available?
        assert_equal "openai", Agent.chat.provider.slug
      end
    end
  end

  test "places a model RubyLLM does not list by its family name" do
    with_agent_model("claude-next") do
      with_ruby_llm(anthropic_api_key: "test-key") do
        assert Agent.available?
        assert_equal "claude-next", Agent.chat.model.id
        assert_equal "anthropic", Agent.chat.provider.slug
      end
    end

    with_agent_model("gpt-next") do
      assert_match "Set OPENAI_API_KEY", assert_raises(Agent::Unavailable) { Agent.chat }.message
    end
  end

  test "needs to be told the provider of a model whose name does not give it away" do
    with_ruby_llm(anthropic_api_key: "test-key") do
      with_agent_model("mystery-1") do
        assert_not Agent.available?
        assert_match "Set AMBIENT_LIVE_AGENT_PROVIDER", assert_raises(Agent::Unavailable) { Agent.chat }.message
      end

      with_agent_model("mystery-1", provider: "anthropic") do
        assert Agent.available?
        assert_equal "mystery-1", Agent.chat.model.id
      end

      with_agent_model("mystery-1", provider: "nobody") do
        assert_not Agent.available?
      end
    end
  end

  test "redacts the provider's key from what it is given" do
    with_ruby_llm(anthropic_api_key: "sk-ant-secret") do
      assert_equal "invalid x-api-key [key]", Agent.redact("invalid x-api-key sk-ant-secret")
    end
  end
end
