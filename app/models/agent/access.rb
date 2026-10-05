# How one account reaches the agent's model: the provider that serves it, and the key it is
# asked with. An account may keep an Anthropic API key of its own (Agent::Key), and that one
# comes before the server's. The server's key is the site owner's: it answers that account and
# no other, so an account made by an invitation asks with a key of its own or not at all. With
# nobody signed in the server's is all there is to tell of, and nothing is asked without a sign-in.
class Agent::Access
  # The one refusal the person can do something about themselves.
  OWN_KEY_REFUSED = "Anthropic did not accept the API key kept with your account. It may have been revoked: " \
    "look in the Claude Console, or put in another under Agent key in Settings."

  def initialize(user)
    @user = user
  end

  def available?
    unavailable_because.nil?
  end

  def chat
    reason = unavailable_because
    raise Agent::Unavailable, reason if reason

    settings.chat(model: Agent.model, provider: provider.slug, assume_model_exists: true)
  end

  # Providers sometimes repeat the key they were sent. What leaves the server never does.
  def redact(text)
    secrets.reduce(text.to_s) { |redacted, secret| redacted.gsub(secret, "[key]") }
  end

  # Why the provider gave no answer, in a sentence fit to show the person: its own words without
  # the key, except where it turned the account's own key away. That the person can mend, so
  # they are told how, whatever asked: the chat, Make or a draft.
  def could_not_answer(error)
    if error.is_a?(RubyLLM::UnauthorizedError) && source == "account"
      OWN_KEY_REFUSED
    else
      "The model provider could not answer: #{redact(error.message).truncate(500)}"
    end
  end

  # Whose key the model is asked with: the account's own, the server's, or nil for nobody's.
  def source
    if own_key
      "account"
    elsif provider && servers_key?
      "server"
    end
  end

  # What the page shows: whether the chat can run, which model answers, and of the key only
  # whose it is and how the account's own ends. Never the key.
  def summary
    { available: available?, model: Agent.model, key: key }
  end

  # An account's own key is one of Anthropic's, so it counts only while the model is theirs.
  def takes_own_key?
    provider&.slug == "anthropic"
  end

  private
    # Nil where the account can keep no key of its own.
    def key
      return unless takes_own_key?

      { source: source, hint: kept&.hint }.tap { |key| key[:unreadable] = true if unreadable? }
    end

    def unavailable_because
      if provider.nil?
        "The agent's model, #{Agent.model}, is not one RubyLLM can place. " \
          "Set AMBIENT_LIVE_AGENT_PROVIDER to the provider that serves it and restart the server."
      elsif own_key.nil? && !servers_key?
        no_key
      end
    end

    # Whether the server's key is there, and this account's to ask with.
    def servers_key?
      missing_settings.none? && may_use_servers_key?
    end

    # The server's key is the site owner's, whatever other accounts there are. With nobody
    # signed in there is no account to keep it from.
    def may_use_servers_key?
      @user.nil? || @user.owner?
    end

    # What to do about it depends on who can: the account's own key is the person's to give,
    # the server's is whoever runs the server's.
    def no_key
      on_the_server = "#{missing_settings.to_sentence} in the server's environment"

      if unreadable?
        "The API key kept with your account can no longer be read. Put it in again under Agent key in Settings."
      elsif !may_use_servers_key? && takes_own_key?
        "The server's API key is its owner's alone. Put in one of your own under Agent key in Settings."
      elsif !may_use_servers_key?
        "The server's API key is its owner's alone, and the agent's model here, #{Agent.model}, takes no key of your own."
      elsif @user.nil? || !takes_own_key?
        "The agent has no API key. Set #{on_the_server} and restart it."
      else
        "The agent has no API key. Put in one of your own under Agent key in Settings, or set #{on_the_server} and restart it."
      end
    end

    def provider
      return @provider if defined?(@provider)

      slug = Rails.configuration.x.agent.provider || listed_provider || family_provider
      @provider = (RubyLLM::Provider.resolve(slug) if slug)
    end

    def listed_provider
      RubyLLM.models.find(Agent.model).provider
    rescue RubyLLM::ModelNotFoundError
      nil
    end

    def family_provider
      Agent::FAMILIES.find { |family, _| Agent.model.start_with?(family) }&.last
    end

    # What the provider cannot work without. RubyLLM names each setting after the environment
    # variable it is read from: anthropic_api_key.
    def required_settings
      provider&.configuration_requirements.to_a
    end

    def missing_settings
      required_settings.reject { |setting| RubyLLM.config.public_send(setting) }.map { |setting| setting.to_s.upcase }
    end

    # RubyLLM's settings for this chat alone: the server's, with the account's key over its own.
    def settings
      own_key ? RubyLLM.context { |config| config.anthropic_api_key = own_key } : RubyLLM
    end

    def secrets
      [ own_key, *required_settings.map { |setting| RubyLLM.config.public_send(setting) } ].compact_blank
    end

    def kept
      return @kept if defined?(@kept)

      @kept = @user&.agent_key
    end

    def own_key
      return @own_key if defined?(@own_key)

      @own_key = (kept.api_key if kept && takes_own_key?)
    rescue ActiveRecord::Encryption::Errors::Decryption
      # Encrypted under a secret the server no longer has.
      @own_key = nil
    end

    def unreadable?
      kept.present? && takes_own_key? && own_key.nil?
    end
end
