require "test_helper"

# Every key here is made up, and every home is a folder made for the test.
class Agent::LocalKeyTest < ActiveSupport::TestCase
  GIVEN = "sk-ant-api03-made-up-for-the-tests-0001"
  CLAUDE_CODE = "sk-ant-api03-made-up-for-the-tests-0002"
  LOGIN = "sk-ant-oat01-made-up-for-the-tests-0003"

  setup { @home = Dir.mktmpdir("ambient-live-home") }
  teardown { FileUtils.remove_entry(@home) }

  test "finds nothing in an empty home" do
    assert_nil find
  end

  test "finds the key the person gave the desktop app" do
    write ".ambient-live/agent.json", version: 1, automatic: true, key: GIVEN

    assert_equal GIVEN, find.key
    assert_equal :given, find.source
    assert_match "~/.ambient-live/agent.json", find.place
  end

  test "finds the key in the env of Claude Code's settings" do
    write ".claude/settings.json", env: { ANTHROPIC_API_KEY: " #{CLAUDE_CODE}\n" }, model: "opus"

    assert_equal CLAUDE_CODE, find.key
    assert_equal :claude_code, find.source
    assert_match "~/.claude/settings.json", find.place
  end

  test "takes the given key before one it finds" do
    write ".ambient-live/agent.json", key: GIVEN
    write ".claude/settings.json", env: { ANTHROPIC_API_KEY: CLAUDE_CODE }

    assert_equal :given, find.source
  end

  test "looks nowhere once the desktop app's switch is off, and still uses a given key" do
    write ".claude/settings.json", env: { ANTHROPIC_API_KEY: CLAUDE_CODE }
    write ".ambient-live/agent.json", automatic: false

    assert_nil find

    write ".ambient-live/agent.json", automatic: false, key: GIVEN
    assert_equal :given, find.source
  end

  test "follows AMBIENT_LIVE_HOME and CLAUDE_CONFIG_DIR" do
    write "elsewhere/agent.json", key: GIVEN
    assert_equal GIVEN, find("AMBIENT_LIVE_HOME" => File.join(@home, "elsewhere")).key

    write "claude-elsewhere/settings.json", env: { ANTHROPIC_API_KEY: CLAUDE_CODE }
    assert_equal CLAUDE_CODE, find("CLAUDE_CONFIG_DIR" => File.join(@home, "claude-elsewhere")).key
  end

  test "passes over a Claude Code login, an admin key and anything that is no key" do
    [ LOGIN, "sk-ant-ort01-made-up-for-the-tests-0004", "sk-ant-admin01-made-up-for-the-tests-0005", "fake", "", 12, nil ].each do |value|
      write ".ambient-live/agent.json", key: value
      write ".claude/settings.json", env: { ANTHROPIC_API_KEY: value }

      assert_nil find, value.inspect
    end
  end

  test "passes over a key that is for a gateway" do
    write ".claude/settings.json", env: { ANTHROPIC_API_KEY: CLAUDE_CODE, ANTHROPIC_BASE_URL: "https://gateway.example.com" }
    assert_nil find

    write ".claude/settings.json", env: { ANTHROPIC_API_KEY: CLAUDE_CODE, ANTHROPIC_BASE_URL: "not a url" }
    assert_nil find

    write ".claude/settings.json", env: { ANTHROPIC_API_KEY: CLAUDE_CODE, ANTHROPIC_BASE_URL: "https://api.anthropic.com" }
    assert_equal CLAUDE_CODE, find.key
  end

  test "never opens Claude Code's credentials" do
    write ".claude/.credentials.json", claudeAiOauth: { accessToken: LOGIN }
    write ".claude.json", primaryApiKey: CLAUDE_CODE

    assert_nil find
  end

  test "reads nothing into a file that is not what it expects" do
    File.write(path(".claude/settings.json"), "{ not json")
    File.write(path(".ambient-live/agent.json"), "[]")
    assert_nil find

    write ".claude/settings.json", env: "ANTHROPIC_API_KEY=#{CLAUDE_CODE}"
    assert_nil find
  end

  test "is not looked for outside development: tests and production have the keys they were given" do
    assert_nil RubyLLM.config.anthropic_api_key
  end

  private
    def find(env = {})
      Agent::LocalKey.find(home: @home, env:)
    end

    def path(name)
      File.join(@home, name).tap { |file| FileUtils.mkdir_p(File.dirname(file)) }
    end

    def write(name, **contents)
      File.write(path(name), JSON.generate(contents))
    end
end
