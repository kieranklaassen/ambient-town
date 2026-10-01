# The agent window's model: which one answers, and whether its provider has a key to answer with.
module Agent
  # The message tells the owner what to set.
  class Unavailable < StandardError; end

  # RubyLLM's registry lists the models that existed when the gem was released. A newer one is
  # placed by its family name.
  FAMILIES = { "claude" => "anthropic", "gpt" => "openai", "gemini" => "gemini" }.freeze

  class << self
    def model
      Rails.configuration.x.agent.model
    end

    def available?
      unavailable_because.nil?
    end

    def chat
      reason = unavailable_because
      raise Unavailable, reason if reason

      RubyLLM.chat(model: model, provider: provider.slug, assume_model_exists: true)
    end

    # Providers sometimes repeat the key they were sent. What leaves the server never does.
    def redact(text)
      required_settings.filter_map { |setting| RubyLLM.config.public_send(setting) }
        .reduce(text.to_s) { |redacted, secret| redacted.gsub(secret, "[key]") }
    end

    private
      def unavailable_because
        if provider.nil?
          "The agent's model, #{model}, is not one RubyLLM can place. " \
            "Set AMBIENT_LIVE_AGENT_PROVIDER to the provider that serves it and restart the server."
        elsif missing_settings.any?
          "The agent has no API key. Set #{missing_settings.to_sentence} in the server's environment and restart it."
        end
      end

      def provider
        slug = Rails.configuration.x.agent.provider || listed_provider || family_provider
        RubyLLM::Provider.resolve(slug) if slug
      end

      def listed_provider
        RubyLLM.models.find(model).provider
      rescue RubyLLM::ModelNotFoundError
        nil
      end

      def family_provider
        FAMILIES.find { |family, _| model.start_with?(family) }&.last
      end

      # What the provider cannot work without. RubyLLM names each setting after the environment
      # variable it is read from: anthropic_api_key.
      def required_settings
        provider&.configuration_requirements.to_a
      end

      def missing_settings
        required_settings.reject { |setting| RubyLLM.config.public_send(setting) }.map { |setting| setting.to_s.upcase }
      end
  end
end
