# An Anthropic API key the person already has on this machine, for when the Rails app runs
# there with none of its own (bin/dev). The desktop app looks in these places and more
# (desktop/agent-key.mjs); a server needs only this half, since whatever the shell that
# started it exports is in ENV already.
#
#   given         the key the person gave the desktop app: ~/.ambient-live/agent.json
#   claude_code   ANTHROPIC_API_KEY in the "env" of Claude Code's settings, ~/.claude/settings.json
#
# The second is something the app finds by itself, and Agent key in the desktop app's
# settings switches that off here too. The model picked there is kept beside the key,
# and is the one asked here as well.
#
# A Claude Code login is not a key. Anthropic keeps it for Claude Code and its own apps, so
# Claude Code's credentials are never opened, and a login token where a key should be is
# passed over.
class Agent::LocalKey
  API_KEY = /\Ask-ant-[A-Za-z0-9_-]{8,}\z/
  # A login token, the token that renews one, and a Console admin key: none can be used here.
  NOT_A_MODELS_KEY = /\Ask-ant-(o[ar]t|admin)/

  # A model as Anthropic names one. The file is the person's to edit, so a name is checked.
  MODEL = /\Aclaude-[a-z0-9.-]{1,80}\z/

  PLACES = {
    given: "~/.ambient-live/agent.json, where the desktop app keeps the key it was given",
    claude_code: "the env of Claude Code's settings, ~/.claude/settings.json"
  }.freeze

  Found = Data.define(:key, :source) do
    def place = PLACES.fetch(source)
  end

  def self.find(...) = new(...).find
  def self.model(...) = new(...).model

  def initialize(home: Dir.home, env: ENV)
    @home, @env = home, env
  end

  # The first key there is, with where it was; nil when there is none.
  def find
    if key = usable(given["key"])
      Found.new(key:, source: :given)
    elsif automatic? && key = from_claude_code
      Found.new(key:, source: :claude_code)
    end
  end

  # The model picked for the agent in the desktop app's settings; nil when none was.
  def model
    picked = given["model"]
    picked if picked.is_a?(String) && picked.match?(MODEL)
  end

  private
    attr_reader :home, :env

    def given
      @given ||= read(File.join(env["AMBIENT_LIVE_HOME"].presence || File.join(home, ".ambient-live"), "agent.json"))
    end

    def automatic?
      given["automatic"] != false
    end

    def from_claude_code
      settings = read(File.join(env["CLAUDE_CONFIG_DIR"].presence || File.join(home, ".claude"), "settings.json"))
      claude_env = settings["env"].is_a?(Hash) ? settings["env"] : {}

      usable(claude_env["ANTHROPIC_API_KEY"]) if for_anthropic?(claude_env["ANTHROPIC_BASE_URL"])
    end

    def usable(value)
      key = value.to_s.strip if value.is_a?(String)
      key if key&.match?(API_KEY) && !key.match?(NOT_A_MODELS_KEY)
    end

    # A key set beside another host's address is that gateway's, not Anthropic's.
    def for_anthropic?(base_url)
      base_url.blank? || URI.parse(base_url.to_s).host == "api.anthropic.com"
    rescue URI::InvalidURIError
      false
    end

    # Missing, unreadable or not a JSON object: nothing was kept there.
    def read(file)
      contents = JSON.parse(File.read(file))
      contents.is_a?(Hash) ? contents : {}
    rescue SystemCallError, JSON::ParserError
      {}
    end
end
