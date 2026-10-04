# The agent window's model: which one answers, and for each account how it is reached.
module Agent
  # The message tells the person what to set.
  class Unavailable < StandardError; end

  # RubyLLM's registry lists the models that existed when the gem was released. A newer one is
  # placed by its family name.
  FAMILIES = { "claude" => "anthropic", "gpt" => "openai", "gemini" => "gemini" }.freeze

  class << self
    # Agent::Key is kept in agent_keys.
    def table_name_prefix
      "agent_"
    end

    def model
      Rails.configuration.x.agent.model
    end

    # The way to the model for whoever is asking: with the key their account keeps, or else the
    # server's. Nobody signed in is nil, and has the server's key alone.
    def for(user)
      Access.new(user)
    end
  end
end
