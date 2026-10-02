require "test_helper"

class Soundcloud::DraftTest < ActiveSupport::TestCase
  FACTS = { name: "Low tide", key: "D dorian", scale: "dorian", chords: %w[ Dm G ], instrument: "Sine", preset: nil,
            sounds: [ { name: "Rain", strokes: 2 }, { name: "harbour bells.wav", strokes: 1 } ], strokes: 3,
            bars: 16, bpm: 120, loopSec: 32, passes: 2, seed: 7, date: "2026-10-02" }.freeze
  TEXT = { title: "Low tide", description: "An ambient piece in D dorian, made in Ambient Town on 2 October 2026.",
           tags: [ "ambient", "d dorian" ] }.freeze
  BETTER = { title: "Low tide", description: "Rain and harbour bells over a sine in D dorian.",
             tags: [ "ambient", "d dorian", "rain" ] }.freeze

  test "suggests the title, the description and the tags the model answered with" do
    with_fake_anthropic do |fake|
      fake.reply_with answer(BETTER)

      assert_equal BETTER, draft.suggestion
      assert_equal 1, fake.requests.size
    end
  end

  test "gives the model the facts and the panel's text as one JSON document, apart from what it is told to do" do
    with_fake_anthropic do |fake|
      fake.reply_with answer(BETTER)
      draft.suggestion

      sent = fake.requests.sole
      assert_equal({ "facts" => FACTS.as_json, "text" => TEXT.as_json }, JSON.parse(sent["messages"].sole["content"].sole["text"]))

      instructions = sent["system"].pluck("text").join
      assert_includes instructions, "Ambient Town"
      assert_includes instructions, "SoundCloud"
      [ 100, 4000, 12, 30 ].each { |limit| assert_match(/\b#{limit}\b/, instructions, "the model is told the limit of #{limit}") }
      assert_no_match(/Low tide|harbour bells/, instructions)
    end
  end

  test "caps what one draft may ask of the provider" do
    with_fake_anthropic do |fake|
      fake.reply_with answer(BETTER)
      draft.suggestion

      assert_equal 8_000, fake.requests.sole["max_tokens"]
    end
  end

  test "cuts a title, a description and a list of tags that are over SoundCloud's limits" do
    with_fake_anthropic do |fake|
      fake.reply_with answer(title: "Low tide #{"t" * 300}", description: "Rain. #{"d" * 5000}", tags: Array.new(20) { |index| "tag #{index}" })
      suggestion = draft.suggestion

      assert_equal 100, suggestion[:title].length
      assert suggestion[:title].start_with?("Low tide ttt")
      assert_equal 4000, suggestion[:description].length
      assert suggestion[:description].start_with?("Rain. ddd")
      assert_equal Array.new(12) { |index| "tag #{index}" }, suggestion[:tags]
    end
  end

  test "tidies the tags: no #, none empty, none twice and none over 30 characters" do
    with_fake_anthropic do |fake|
      fake.reply_with answer(BETTER.merge(tags: [ "#ambient", " ambient ", "", "  ", "#", "harbour bells", "x" * 40 ]))

      assert_equal [ "ambient", "harbour bells", "x" * 30 ], draft.suggestion[:tags]
    end
  end

  test "fails when the model answers with anything but the JSON it was asked for" do
    with_fake_anthropic do |fake|
      [
        "A good title would be Low tide, with a description about the rain.",
        "```json\n#{JSON.generate(BETTER)}\n```",
        "[]",
        JSON.generate(BETTER.except(:description)),
        JSON.generate(BETTER.merge(title: nil)),
        JSON.generate(BETTER.merge(tags: "ambient")),
        JSON.generate(BETTER.merge(tags: [ "ambient", 7 ]))
      ].each do |said|
        fake.reply_with FakeAnthropic.text(said)

        error = assert_raises(Soundcloud::Draft::Failed, "expected #{said.truncate(60)} to fail") { draft.suggestion }
        assert_equal "The model did not answer with a title, a description and tags.", error.message
      end
    end
  end

  test "fails with what the provider said, without the key, when the provider refuses" do
    with_fake_anthropic(api_key: "sk-ant-secret") do |fake|
      fake.reply_with FakeAnthropic.error(401, "invalid x-api-key sk-ant-secret", type: "authentication_error")

      error = assert_raises(Soundcloud::Draft::Failed) { draft.suggestion }
      assert_equal "The model provider could not answer: invalid x-api-key [key]", error.message
    end
  end

  private
    # A draft as the controller builds it: from parsed JSON, so with string keys throughout.
    def draft
      Soundcloud::Draft.new(facts: FACTS.as_json, text: TEXT.as_json)
    end

    def answer(text)
      FakeAnthropic.text JSON.generate(text)
    end
end
