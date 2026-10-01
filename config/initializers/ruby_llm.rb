# The agent window asks a language model for its next move through RubyLLM (see Agent).
# The keys are the owner's to supply, from the environment or the Rails credentials;
# changing the model to another provider's is all it takes to switch provider.
RubyLLM.configure do |config|
  credentials = Rails.application.credentials

  config.anthropic_api_key = ENV["ANTHROPIC_API_KEY"].presence || credentials.dig(:anthropic, :api_key)
  config.openai_api_key = ENV["OPENAI_API_KEY"].presence || credentials.dig(:openai, :api_key)
  config.gemini_api_key = ENV["GEMINI_API_KEY"].presence || credentials.dig(:gemini, :api_key)

  # Another host speaking Anthropic's API: a gateway, or test/support/fake_anthropic.rb.
  config.anthropic_api_base = ENV["ANTHROPIC_API_BASE"]

  # Somebody is waiting on the answer: try a failed request once more, not three times.
  config.max_retries = 1
end

Rails.application.configure do
  config.x.agent.model = ENV["AMBIENT_LIVE_AGENT_MODEL"].presence || "claude-sonnet-5-5"

  # Only for a model whose provider neither RubyLLM's registry nor its name gives away.
  config.x.agent.provider = ENV["AMBIENT_LIVE_AGENT_PROVIDER"].presence
end
