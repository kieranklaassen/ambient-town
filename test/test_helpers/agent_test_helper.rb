require_relative "../support/fake_anthropic"

# Whatever the shell exports, tests begin with no provider keys and the default model,
# so nothing here can reach a real provider or wait on its retries.
RubyLLM.configure do |config|
  config.anthropic_api_key = config.openai_api_key = config.gemini_api_key = nil
  config.anthropic_api_base = nil
  config.max_retries = 0
end
Rails.configuration.x.agent.model = "claude-sonnet-5-5"
Rails.configuration.x.agent.provider = nil

module AgentTestHelper
  # As if the owner had set a key, with RubyLLM pointed at a FakeAnthropic the block can script.
  def with_fake_anthropic(api_key: "test-key")
    fake = FakeAnthropic.new.start
    with_ruby_llm(anthropic_api_key: api_key, anthropic_api_base: fake.url) { yield fake }
  ensure
    fake&.stop
  end

  def with_ruby_llm(**settings)
    previous = settings.keys.index_with { |setting| RubyLLM.config.public_send(setting) }
    settings.each { |setting, value| RubyLLM.config.public_send("#{setting}=", value) }
    yield
  ensure
    previous.each { |setting, value| RubyLLM.config.public_send("#{setting}=", value) }
  end

  def with_agent_model(model, provider: nil)
    agent = Rails.configuration.x.agent
    previous = [ agent.model, agent.provider ]
    agent.model, agent.provider = model, provider
    yield
  ensure
    agent.model, agent.provider = previous
  end
end

ActiveSupport.on_load(:active_support_test_case) do
  include AgentTestHelper
end
