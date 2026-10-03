require "test_helper"

class Agent::TurnTest < ActiveSupport::TestCase
  test "is valid with a conversation that ends on the person or a tool result" do
    assert_predicate turn(messages: [ { role: "user", content: "hi" } ]), :valid?
    assert_predicate turn(context: nil, tools: nil, messages: [ { role: "user", content: "hi" } ]), :valid?
    assert_predicate turn(messages: [
      { role: "user", content: "hi" },
      { role: "assistant", content: nil, tool_calls: [ { id: "toolu_1", name: "get_state", arguments: {} } ] },
      { role: "tool", tool_call_id: "toolu_1", content: "" }
    ]), :valid?
  end

  test "explains what is wrong in a sentence" do
    assert_equal "Messages can't be blank", sentence_for(turn(messages: []))
    assert_equal "Messages must end with the person's message or a tool result",
      sentence_for(turn(messages: [ { role: "user", content: "hi" }, { role: "assistant", content: "Hello." } ]))
    assert_equal "Context must be text and Tools must be a list",
      sentence_for(turn(context: { guide: "…" }, tools: "get_state", messages: [ { role: "user", content: "hi" } ]))
  end

  test "caps what one request may ask of the provider" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.text("Hello.")
      turn(messages: [ { role: "user", content: "hi" } ]).reply

      assert_equal Agent::Turn::MAX_OUTPUT_TOKENS, fake.requests.last["max_tokens"]
    end
  end

  test "lets the provider cache the tools, the preamble and the guide, which no turn changes" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.text("Hello."), FakeAnthropic.text("Hello.")
      turn(context: "The guide.", messages: [ { role: "user", content: "hi" } ]).reply

      preamble, context = fake.requests.last["system"]
      assert_equal({ "type" => "text", "text" => Agent::Turn::PREAMBLE }, preamble)
      assert_equal({ "type" => "text", "text" => "The guide.", "cache_control" => { "type" => "ephemeral" } }, context)

      # With no guide, up to the preamble's end.
      turn(context: nil, messages: [ { role: "user", content: "hi" } ]).reply
      assert_equal [ { "type" => "text", "text" => Agent::Turn::PREAMBLE, "cache_control" => { "type" => "ephemeral" } } ],
        fake.requests.last["system"]
    end
  end

  test "lets the provider cache the conversation so far, which each step only adds to" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.text("Hello.")
      turn(messages: [ { role: "user", content: "hi" } ]).reply

      assert_equal({ "type" => "ephemeral" }, fake.requests.last["cache_control"])
    end
  end

  test "reports why the model stopped" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.message([ { type: "text", text: "Once upon" } ], stop_reason: "max_tokens")

      assert_equal :max_tokens, turn(messages: [ { role: "user", content: "a long story" } ]).reply[:finish_reason]
    end
  end

  test "answers with zero usage when the provider reports none" do
    with_fake_anthropic do |fake|
      status, body = FakeAnthropic.text("Hello.")
      fake.reply_with [ status, body.except(:usage) ]

      reply = turn(messages: [ { role: "user", content: "hi" } ]).reply
      assert_equal "Hello.", reply[:message][:content]
      assert_equal({ input: 0, output: 0 }, reply[:usage])
    end
  end

  private
    # A turn as the controller builds it: from parsed JSON, so with string keys throughout.
    def turn(context: "The guide.", tools: [ { name: "get_state" } ], messages:)
      Agent::Turn.new({ context: context, tools: tools, messages: messages }.as_json)
    end

    def sentence_for(turn)
      turn.validate
      turn.errors.full_messages.to_sentence
    end
end
