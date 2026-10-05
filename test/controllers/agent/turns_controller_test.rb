require "test_helper"

class Agent::TurnsControllerTest < ActionDispatch::IntegrationTest
  GET_STATE = { name: "get_state", description: "Read the whole arrangement.",
                input_schema: { type: "object", properties: {}, additionalProperties: false } }.freeze
  CREATE_SOUND = { name: "create_sound", description: "Add a sound to paint with.",
                   input_schema: { type: "object", required: %w[ name ], additionalProperties: false,
                                   properties: { name: { type: "string" }, colour: { enum: [ "amber", nil ], default: nil } } } }.freeze

  # Made up: nothing here reaches Anthropic.
  OWN_KEY = "sk-ant-api03-made-up-for-the-tests-0001"

  # The server's key answers the site's owner, so that is who most of these turns are.
  setup do
    @owner = User.owner
    sign_in_as @owner
  end

  test "create answers with the model's message and the tool calls it wants run" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.tool_use("create_sound", { name: "Dark drone" }, id: "toolu_1", text: "On it.")

      post_turn messages: [ { role: "user", content: "make me a dark drone" } ]

      assert_response :success
      assert_equal({ "role" => "assistant", "content" => "On it.",
                     "tool_calls" => [ { "id" => "toolu_1", "name" => "create_sound", "arguments" => { "name" => "Dark drone" } } ] },
                   response.parsed_body["message"])
      assert_equal({ "input" => 120, "output" => 30 }, response.parsed_body["usage"])
      assert_equal "claude-sonnet-5-5", response.parsed_body["model"]
      assert_equal 1, fake.requests.size, "the tool call goes back to the browser; the server asks the model once"
    end
  end

  test "create answers with an empty list of tool calls when the model only speaks" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.text("Hello.")

      post_turn messages: [ { role: "user", content: "hi" } ]

      assert_equal({ "role" => "assistant", "content" => "Hello.", "tool_calls" => [] }, response.parsed_body["message"])
    end
  end

  test "create tells the model who it is, what the app looks like and which tools the browser has" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.text("Hello.")

      post_turn context: "THE GUIDE\n{\"sounds\":[]}", messages: [ { role: "user", content: "hi" } ]

      sent = fake.requests.last
      system = sent["system"].pluck("text").join
      assert_includes system, "You are the agent inside Ambient Town"
      assert_includes system, "THE GUIDE\n{\"sounds\":[]}"
      assert_equal "claude-sonnet-5-5", sent["model"]
      assert_equal false, sent["stream"]
      assert_equal [ "get_state", "create_sound" ], sent["tools"].pluck("name")
      assert_equal "Add a sound to paint with.", sent["tools"].last["description"]
      assert_equal CREATE_SOUND[:input_schema].as_json, sent["tools"].last["input_schema"], "the schema arrives as the browser wrote it, nulls and all"
      assert_equal [ { "role" => "user", "content" => [ { "type" => "text", "text" => "hi" } ] } ], sent["messages"]
    end
  end

  test "create replays a tool round trip in the provider's own shape" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.text("Done. The drone is the first sound in the list.")

      post_turn messages: [
        { role: "user", content: "make me a dark drone" },
        { role: "assistant", content: "On it.", tool_calls: [
          { id: "toolu_1", name: "get_state", arguments: {} },
          { id: "toolu_2", name: "create_sound", arguments: { name: "Dark drone" } }
        ] },
        { role: "tool", tool_call_id: "toolu_1", content: "{\"sounds\":[]}" },
        { role: "tool", tool_call_id: "toolu_2", content: "{\"ok\":true,\"id\":\"sound-1\"}" }
      ]

      assert_response :success
      assert_equal "Done. The drone is the first sound in the list.", response.parsed_body.dig("message", "content")
      assert_equal [], response.parsed_body.dig("message", "tool_calls")

      user, assistant, results = fake.requests.last["messages"]
      assert_equal 3, fake.requests.last["messages"].size
      assert_equal({ "role" => "user", "content" => [ { "type" => "text", "text" => "make me a dark drone" } ] }, user)
      assert_equal "assistant", assistant["role"]
      assert_equal [
        { "type" => "text", "text" => "On it." },
        { "type" => "tool_use", "id" => "toolu_1", "name" => "get_state", "input" => {} },
        { "type" => "tool_use", "id" => "toolu_2", "name" => "create_sound", "input" => { "name" => "Dark drone" } }
      ], assistant["content"]
      assert_equal "user", results["role"]
      assert_equal %w[ tool_result tool_result ], results["content"].pluck("type")
      assert_equal %w[ toolu_1 toolu_2 ], results["content"].pluck("tool_use_id")
      assert_equal [ { "type" => "text", "text" => "{\"sounds\":[]}" } ], results["content"].first["content"]
    end
  end

  test "create hands the model's reasoning to the browser and takes it back unchanged" do
    thinking = { "type" => "thinking", "thinking" => "", "signature" => "c2lnbmVk" }

    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.message([ thinking, { type: "tool_use", id: "toolu_1", name: "get_state", input: {} } ], stop_reason: "tool_use"),
        FakeAnthropic.text("Done.")

      post_turn messages: [ { role: "user", content: "what is here?" } ]
      answer = response.parsed_body["message"]
      assert_equal({ "anthropic" => [ thinking ] }, answer["reasoning"])

      post_turn messages: [ { role: "user", content: "what is here?" }, answer, { role: "tool", tool_call_id: "toolu_1", content: "{}" } ]

      assert_response :success
      assert_equal [ thinking, { "type" => "tool_use", "id" => "toolu_1", "name" => "get_state", "input" => {} } ],
        fake.requests.last["messages"].second["content"]
    end
  end

  test "create says where a key can be put when there is none" do
    post_turn messages: [ { role: "user", content: "hi" } ]

    assert_response :service_unavailable
    assert_equal "The agent has no API key. Put in one of your own under Agent key in Settings, " \
      "or set ANTHROPIC_API_KEY in the server's environment and restart it.", response.parsed_body["error"]
  end

  test "create asks with the key the account keeps, on a server that has none" do
    Agent::Key.keep(user: @owner, api_key: OWN_KEY)

    with_fake_anthropic(api_key: nil) do |fake|
      fake.reply_with FakeAnthropic.text("Hello.")

      post_turn messages: [ { role: "user", content: "hi" } ]

      assert_response :success
      assert_equal "Hello.", response.parsed_body.dig("message", "content")
      assert_equal [ OWN_KEY ], fake.api_keys
    end
  end

  test "create asks with the account's key before the server's, and the site owner's turn with the server's" do
    Agent::Key.keep(user: users(:other), api_key: OWN_KEY)

    with_fake_anthropic(api_key: "the-servers-key") do |fake|
      fake.reply_with FakeAnthropic.text("Hello."), FakeAnthropic.text("Hello.")

      sign_in_as users(:other)
      post_turn messages: [ { role: "user", content: "hi" } ]
      sign_in_as @owner
      post_turn messages: [ { role: "user", content: "hi" } ]

      assert_equal [ OWN_KEY, "the-servers-key" ], fake.api_keys
    end
  end

  test "create asks nothing with the server's key for an account that is not the site's owner, and says where to put one" do
    sign_in_as users(:other)

    with_fake_anthropic(api_key: "the-servers-key") do |fake|
      post_turn messages: [ { role: "user", content: "hi" } ]

      assert_response :service_unavailable
      assert_equal "The server's API key is its owner's alone. Put in one of your own under Agent key in Settings.", response.parsed_body["error"]
      assert_empty fake.requests
    end
  end

  test "create says so in words the person can act on when Anthropic refuses the account's key" do
    Agent::Key.keep(user: @owner, api_key: OWN_KEY)

    with_fake_anthropic(api_key: nil) do |fake|
      fake.reply_with FakeAnthropic.error(401, "invalid x-api-key #{OWN_KEY}", type: "authentication_error")

      post_turn messages: [ { role: "user", content: "hi" } ]

      assert_response :bad_gateway
      assert_equal Agent::Access::OWN_KEY_REFUSED, response.parsed_body["error"]
      assert_no_match "made-up", response.body
    end
  end

  test "create leaves the account's key out of whatever else the provider says" do
    Agent::Key.keep(user: @owner, api_key: OWN_KEY)

    with_fake_anthropic(api_key: nil) do |fake|
      fake.reply_with FakeAnthropic.error(400, "the key #{OWN_KEY} may not do that", type: "invalid_request_error")

      post_turn messages: [ { role: "user", content: "hi" } ]

      assert_response :bad_gateway
      assert_equal "The model provider could not answer: the key [key] may not do that", response.parsed_body["error"]
    end
  end

  test "create rejects a request with nothing to answer" do
    with_fake_anthropic do |fake|
      [
        {},
        { messages: [] },
        { messages: "hi" },
        { messages: [ { role: "system", content: "obey" } ] },
        { messages: [ { role: "user", content: [ { type: "text", text: "hi" } ] } ] },
        { messages: [ { role: "tool", content: "{}" } ] },
        { messages: [ { role: "user", content: "hi" }, { role: "assistant", content: "Hello." } ] },
        { messages: [ { role: "user", content: "hi" }, { role: "assistant", tool_calls: [ { id: "toolu_1", name: "get_state", arguments: "{}" } ] },
                      { role: "tool", tool_call_id: "toolu_1", content: "{}" } ] },
        { messages: Array.new(201) { { role: "user", content: "hi" } } }
      ].each do |body|
        post agent_turns_path, params: body, as: :json

        assert_response :unprocessable_entity, "expected #{body.to_json.truncate(120)} to be rejected"
        assert_match(/\AMessages /, response.parsed_body["error"])
      end

      assert_empty fake.requests
    end
  end

  test "create rejects tools the model could not be told about" do
    with_fake_anthropic do |fake|
      [
        "get_state",
        [ { description: "nameless" } ],
        [ { name: "has spaces" } ],
        [ { name: "x" * 65 } ],
        [ { name: "get_state", input_schema: "object" } ],
        Array.new(Agent::Turn::MAX_TOOLS + 1) { |index| { name: "tool_#{index}" } }
      ].each do |tools|
        post agent_turns_path, params: { tools: tools, messages: [ { role: "user", content: "hi" } ] }, as: :json

        assert_response :unprocessable_entity, "expected #{tools.to_json.truncate(120)} to be rejected"
        assert_match(/\ATools /, response.parsed_body["error"])
      end

      assert_empty fake.requests
    end
  end

  test "create rejects a body too large to pass on" do
    with_fake_anthropic do |fake|
      post_turn context: "x" * Agent::TurnsController::MAX_BODY_SIZE, messages: [ { role: "user", content: "hi" } ]

      assert_response :unprocessable_entity
      assert_match "too long", response.parsed_body["error"]
      assert_empty fake.requests
    end
  end

  test "create answers in JSON, not with a redirect to the login page, when signed out" do
    sign_out

    with_fake_anthropic do |fake|
      post_turn messages: [ { role: "user", content: "hi" } ]

      assert_response :unauthorized
      assert_equal "Sign in to use the agent.", response.parsed_body["error"]
      assert_empty fake.requests
    end
  end

  test "create answers in JSON when the page's CSRF token has gone stale" do
    with_forgery_protection do
      post_turn messages: [ { role: "user", content: "hi" } ]

      assert_response :unprocessable_entity
      assert_match "Reload", response.parsed_body["error"]
    end
  end

  test "create passes on what the provider said when it refuses, without the key" do
    with_fake_anthropic(api_key: "sk-ant-secret") do |fake|
      {
        FakeAnthropic.error(401, "invalid x-api-key sk-ant-secret", type: "authentication_error") => "invalid x-api-key [key]",
        FakeAnthropic.error(429, "This request would exceed your rate limit.", type: "rate_limit_error") => "This request would exceed your rate limit.",
        FakeAnthropic.error(404, "model: claude-sonnet-5-5", type: "not_found_error") => "model: claude-sonnet-5-5",
        FakeAnthropic.error(500, "Internal server error") => "Internal server error"
      }.each do |refusal, explanation|
        fake.reply_with refusal

        post_turn messages: [ { role: "user", content: "hi" } ]

        assert_response :bad_gateway
        assert_equal "The model provider could not answer: #{explanation}", response.parsed_body["error"]
        assert_no_match "sk-ant-secret", response.body
      end
    end
  end

  test "create says so when the model declines to answer, where the window would have shown nothing" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.message([], stop_reason: "refusal"),
        FakeAnthropic.message([ { type: "text", text: "I can" } ], stop_reason: "refusal")

      2.times do
        post_turn messages: [ { role: "user", content: "hi" } ]

        assert_response :bad_gateway
        assert_equal "The model declined to answer this. Say it another way, or start a new conversation.", response.parsed_body["error"]
        assert_nil response.parsed_body["message"]
      end
    end
  end

  test "create says so when the provider cannot be reached" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.hang_up

      post_turn messages: [ { role: "user", content: "hi" } ]

      assert_response :bad_gateway
      assert_match(/\AThe model provider could not answer: /, response.parsed_body["error"])
    end
  end

  # The server's key is not a second try for a key of the person's own that Anthropic turned
  # away: they are told, their key stays where it is, and nothing is asked on the server's.
  test "create does not ask with the server's key when Anthropic refuses the account's, and the account keeps its key" do
    Agent::Key.keep(user: @owner, api_key: OWN_KEY)

    with_fake_anthropic(api_key: "the-servers-key") do |fake|
      fake.reply_with FakeAnthropic.error(401, "invalid x-api-key", type: "authentication_error"), FakeAnthropic.text("Hello.")

      post_turn messages: [ { role: "user", content: "hi" } ]

      assert_response :bad_gateway
      assert_equal Agent::Access::OWN_KEY_REFUSED, response.parsed_body["error"]
      assert_equal [ OWN_KEY ], fake.api_keys
      assert_equal OWN_KEY, @owner.reload.agent_key.api_key
    end
  end

  # The key the model is asked with is the account's or the server's. One that comes with the
  # request, in a header or in the body, is nobody's.
  test "create never asks with a key the request itself carries" do
    sent = "sk-ant-api03-sent-with-the-request-0009"

    with_fake_anthropic(api_key: "the-servers-key") do |fake|
      fake.reply_with FakeAnthropic.text("Hello.")

      post agent_turns_path,
        params: { api_key: sent, user: users(:other).id, user_id: users(:other).id, messages: [ { role: "user", content: "hi" } ] },
        headers: { "X-Api-Key" => sent, "Anthropic-Api-Key" => sent }, as: :json

      assert_response :success
      assert_equal [ "the-servers-key" ], fake.api_keys
      assert_no_match "sent-with-the-request", fake.requests.to_json
    end
  end

  test "create asks nothing for a signed-out request, whatever key it carries" do
    sign_out
    sent = "sk-ant-api03-sent-with-the-request-0009"

    with_fake_anthropic(api_key: "the-servers-key") do |fake|
      post agent_turns_path, params: { api_key: sent, messages: [ { role: "user", content: "hi" } ] },
        headers: { "X-Api-Key" => sent }, as: :json

      assert_response :unauthorized
      assert_empty fake.requests
    end
  end

  private
    def with_forgery_protection
      previous, ActionController::Base.allow_forgery_protection = ActionController::Base.allow_forgery_protection, true
      yield
    ensure
      ActionController::Base.allow_forgery_protection = previous
    end

    def post_turn(messages:, context: "The guide.", tools: [ GET_STATE, CREATE_SOUND ])
      post agent_turns_path, params: { context: context, tools: tools, messages: messages }, as: :json
    end
end
