require "test_helper"

class Soundcloud::DraftsControllerTest < ActionDispatch::IntegrationTest
  # A piece never saved, with the chords off: the page sends a null and an empty list.
  FACTS = { name: nil, key: "D dorian", scale: "dorian", chords: [], instrument: "Sine", preset: "Glass",
            sounds: [ { name: "Rain", strokes: 2 }, { name: "harbour bells.wav", strokes: 1 } ], strokes: 3,
            bars: 16, bpm: 120, loopSec: 32, passes: 2, seed: 7, date: "2026-10-02" }.freeze
  TEXT = { title: "D dorian, 2 October 2026", description: "An ambient piece in D dorian, made in Ambient Town on 2 October 2026.",
           tags: [ "ambient", "d dorian" ] }.freeze
  BETTER = { title: "Rain and harbour bells", description: "Rain and harbour bells over a sine in D dorian.",
             tags: [ "ambient", "d dorian", "rain" ] }.freeze

  # The site's owner, whom the server's key answers.
  setup do
    @user = User.owner
    sign_in_as(@user)
  end

  test "create answers with the model's title, description and tags" do
    with_fake_anthropic do |fake|
      fake.reply_with answer(BETTER)

      post_draft

      assert_response :success
      assert_equal BETTER.as_json, response.parsed_body
      assert_equal 1, fake.requests.size
    end
  end

  test "create gives the model the facts as the page sent them, and no sound of the account's that is not among them" do
    @user.samples.create!(name: "Thunder", audio_file: { io: file_fixture("tone.wav").open, filename: "tone.wav", content_type: "audio/wav" })

    with_fake_anthropic do |fake|
      fake.reply_with answer(BETTER)

      post_draft

      sent = fake.requests.sole
      assert_equal({ "facts" => FACTS.as_json, "text" => TEXT.as_json }, JSON.parse(sent["messages"].sole["content"].sole["text"]))
      assert_no_match(/Thunder|tone\.wav/, sent.to_json)
    end
  end

  test "create cuts a title of 300 characters to 100 and twenty tags to twelve" do
    with_fake_anthropic do |fake|
      fake.reply_with answer(BETTER.merge(title: "t" * 300, tags: Array.new(20) { |index| "tag #{index}" }))

      post_draft

      assert_response :success
      assert_equal 100, response.parsed_body["title"].length
      assert_equal Array.new(12) { |index| "tag #{index}" }, response.parsed_body["tags"]
    end
  end

  test "create says so when the model answers in prose" do
    with_fake_anthropic do |fake|
      fake.reply_with FakeAnthropic.text("A good title would be Rain and harbour bells.")

      post_draft

      assert_response :bad_gateway
      assert_equal({ "error" => "The model did not answer with a title, a description and tags." }, response.parsed_body)
    end
  end

  test "create passes on what the provider said when it refuses, without the key" do
    with_fake_anthropic(api_key: "sk-ant-secret") do |fake|
      fake.reply_with FakeAnthropic.error(401, "invalid x-api-key sk-ant-secret", type: "authentication_error")

      post_draft

      assert_response :bad_gateway
      assert_equal "The model provider could not answer: invalid x-api-key [key]", response.parsed_body["error"]
      assert_no_match "sk-ant-secret", response.body
    end
  end

  test "create says which key to set when there is none" do
    post_draft

    assert_response :service_unavailable
    assert_match "set ANTHROPIC_API_KEY", response.parsed_body["error"]
  end

  test "create asks with the key the account keeps, on a server that has none" do
    Agent::Key.keep(user: @user, api_key: "sk-ant-api03-made-up-for-the-tests-0001")

    with_fake_anthropic(api_key: nil) do |fake|
      fake.reply_with answer(BETTER)

      post_draft

      assert_response :success
      assert_equal [ "sk-ant-api03-made-up-for-the-tests-0001" ], fake.api_keys
    end
  end

  test "create says so in words the person can act on when Anthropic refuses the account's key" do
    Agent::Key.keep(user: @user, api_key: "sk-ant-api03-made-up-for-the-tests-0001")

    with_fake_anthropic(api_key: nil) do |fake|
      fake.reply_with FakeAnthropic.error(401, "invalid x-api-key sk-ant-api03-made-up-for-the-tests-0001", type: "authentication_error")

      post_draft

      assert_response :bad_gateway
      assert_equal Agent::Access::OWN_KEY_REFUSED, response.parsed_body["error"]
      assert_no_match "made-up", response.body
    end
  end

  test "create answers in JSON, not with a redirect to the login page, when signed out" do
    sign_out

    with_fake_anthropic do |fake|
      post_draft

      assert_response :unauthorized
      assert_equal "Sign in to upload to SoundCloud.", response.parsed_body["error"]
      assert_empty fake.requests
    end
  end

  test "create refuses facts too large to pass on" do
    with_fake_anthropic do |fake|
      post_draft facts: FACTS.merge(sounds: [ { name: "x" * Soundcloud::DraftsController::MAX_BODY_SIZE, strokes: 1 } ])

      assert_response :unprocessable_entity
      assert_equal "The piece and its text are too large to draft from.", response.parsed_body["error"]
      assert_empty fake.requests
    end
  end

  private
    def post_draft(facts: FACTS, text: TEXT)
      post soundcloud_draft_path, params: { facts: facts, text: text }, as: :json
    end

    def answer(text)
      FakeAnthropic.text JSON.generate(text)
    end
end
