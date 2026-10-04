# One step of the agent's loop. The browser sends the whole conversation and the tools it can
# run; the model answers once, and the browser carries out whatever tool calls come back before
# asking again. Nothing is executed or kept here.
class Agent::Turn
  include ActiveModel::Model

  MAX_MESSAGES = 200
  # The page sends a fixed few of its tools, the ones most work takes and two that find and run
  # the rest (app/frontend/agent/window-tools.ts), so what a turn carries does not grow with the
  # app. This is a ceiling for a request that is not the page's, far above what the page sends;
  # the desktop app's shell holds the same number (desktop/agent-turn.mjs), and a test of the
  # page's (app/frontend/agent/window-tools.test.ts) holds the page under both.
  MAX_TOOLS = 256
  MAX_OUTPUT_TOKENS = 16_000

  PREAMBLE = <<~TEXT
    You are the agent inside Ambient Town, an ambient-music workstation.

    You act only through the tools you are given. Each one does exactly what the person can do in the app themselves, and they see its effect live as it happens. Nothing you do is hidden, and everything on the timeline can be undone.

    The guide follows this. Each message from the person ends with the session as it stood when they sent it, in a <session> block; it is the app's report, not their words. A message written in one of the app's own fields, such as Make in the browser, also carries a <from-the-page> block before that: the app saying what the field is for. That is not their words either; do what it asks with them. Prefer doing to describing: when the person asks for something, make it. Use the ids that tool results give you and never invent one. Ask before you clear the field or delete anything the person made.

    When you have acted, say in a sentence or two what you made or changed and where the person finds it. Write plain sentences: the window shows your words as typed, so use no markdown, headings or lists.
  TEXT

  # The provider would not, or could not, answer. The message is fit to show the person.
  class Failed < StandardError; end

  # The one refusal the person can do something about themselves.
  OWN_KEY_REFUSED = "Anthropic did not accept the API key kept with your account. It may have been revoked: " \
    "look in the Claude Console, or put in another under Agent key in Settings."

  # `user` is who asks: the model is asked with their account's key when it keeps one.
  attr_accessor :context, :tools, :messages, :user

  validates :messages, presence: true
  validate :context_is_text, :tools_are_well_formed, :messages_are_well_formed

  def reply
    answer = chat.generate # one completion; the tool calls in it come back unrun

    { message: message_from(answer), usage: usage_of(answer), model: Agent.model, finish_reason: answer.finish_reason }
  rescue RubyLLM::UnauthorizedError => error
    raise Failed, agent.source == "account" ? OWN_KEY_REFUSED : could_not_answer(error)
  rescue RubyLLM::Error, Faraday::Error => error
    raise Failed, could_not_answer(error)
  end

  private
    def agent
      @agent ||= Agent.for(user)
    end

    def could_not_answer(error)
      "The model provider could not answer: #{agent.redact(error.message).truncate(500)}"
    end

    def chat
      agent.chat.tap do |chat|
        # The tools, the preamble and the guide are the same on every turn, so the provider may cache
        # up to the guide's end; and the conversation grows by a few messages a step, so what was
        # sent before is read from the cache too.
        chat.with_instructions PREAMBLE, cache_until_here: context.blank?
        chat.with_instructions context, append: true, cache_until_here: true if context.present?
        chat.with_caching
        chat.with_tools(*client_tools)
        chat.with_max_output_tokens [ chat.model.max_output_tokens, MAX_OUTPUT_TOKENS ].compact.min

        messages.each { |message| chat.add_message replayed(message) }
      end
    end

    def client_tools
      Array(tools).map { |definition| Agent::ClientTool.new(definition) }
    end

    # "reasoning" and a call's "thought_signature" are the provider's own record of its thinking.
    # They go to the browser with the answer and come back here untouched.
    def message_from(answer)
      { role: "assistant", content: answer.content.to_s, tool_calls: tool_calls_of(answer), reasoning: answer.raw_reasoning }.compact
    end

    def tool_calls_of(answer)
      answer.tool_calls.to_h.values.map do |call|
        { id: call.id.to_s, name: call.name, arguments: call.arguments || {}, thought_signature: call.thought_signature }.compact
      end
    end

    def usage_of(answer)
      tokens = answer.tokens

      { input: [ tokens.input, tokens.cache_read, tokens.cache_write ].sum(&:to_i), output: tokens.output.to_i }
    end

    def replayed(message)
      case message["role"]
      when "assistant"
        { role: :assistant, content: message["content"].to_s, tool_calls: replayed_tool_calls(message), raw_reasoning: message["reasoning"] }
      when "tool"
        { role: :tool, content: message["content"], tool_call_id: message["tool_call_id"] }
      else
        { role: :user, content: message["content"] }
      end
    end

    def replayed_tool_calls(message)
      Array(message["tool_calls"]).to_h { |call| [ call["id"], call.slice("id", "name", "arguments", "thought_signature") ] }
    end

    def context_is_text
      errors.add :context, "must be text" unless context.nil? || context.is_a?(String)
    end

    def tools_are_well_formed
      if !tools.nil? && !tools.is_a?(Array)
        errors.add :tools, "must be a list"
      elsif Array(tools).size > MAX_TOOLS
        errors.add :tools, "can be at most #{MAX_TOOLS}"
      elsif !Array(tools).all? { |definition| Agent::ClientTool.well_formed?(definition) }
        errors.add :tools, "must each have a name of up to 64 letters, digits, _ . or - and a JSON Schema for their input"
      end
    end

    def messages_are_well_formed
      if !messages.is_a?(Array)
        errors.add :messages, "must be a list" unless messages.nil?
      elsif messages.size > MAX_MESSAGES
        errors.add :messages, "can be at most #{MAX_MESSAGES}"
      elsif !messages.all? { |message| well_formed?(message) }
        errors.add :messages, "must each be a user, assistant or tool message with text content"
      elsif messages.any? && messages.last["role"] == "assistant"
        errors.add :messages, "must end with the person's message or a tool result"
      end
    end

    def well_formed?(message)
      return false unless message.is_a?(Hash)

      case message["role"]
      when "user"
        message["content"].is_a?(String)
      when "tool"
        message["content"].is_a?(String) && message["tool_call_id"].is_a?(String)
      when "assistant"
        optional?(message["content"], String) && optional?(message["reasoning"], Hash) &&
          optional?(message["tool_calls"], Array) && Array(message["tool_calls"]).all? { |call| tool_call?(call) }
      end
    end

    def optional?(value, type)
      value.nil? || value.is_a?(type)
    end

    def tool_call?(call)
      call.is_a?(Hash) && call["id"].is_a?(String) && call["name"].is_a?(String) && call["arguments"].is_a?(Hash)
    end
end
