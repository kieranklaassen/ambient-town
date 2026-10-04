# A stand-in for Anthropic's Messages API, so the agent can be exercised with no key and no network.
#
# In tests, queue the replies and read back what was sent:
#
#   fake = FakeAnthropic.new.start
#   fake.reply_with FakeAnthropic.tool_use("get_state"), FakeAnthropic.text("Done.")
#   RubyLLM.config.anthropic_api_base = fake.url
#   ...
#   fake.requests.last["system"]
#   fake.stop
#
# By hand, it serves a small fixed conversation (see Demo) until interrupted:
#
#   ruby test/support/fake_anthropic.rb 4010
#   ANTHROPIC_API_KEY=fake ANTHROPIC_API_BASE=http://127.0.0.1:4010 bin/dev
require "json"
require "securerandom"
require "socket"

class FakeAnthropic
  USAGE = { input_tokens: 120, output_tokens: 30 }.freeze

  class << self
    def text(text)
      message [ { type: "text", text: text } ], stop_reason: "end_turn"
    end

    def tool_use(name, input = {}, id: "toolu_#{SecureRandom.hex(6)}", text: nil)
      blocks = [ { type: "tool_use", id: id, name: name, input: input } ]
      blocks.unshift({ type: "text", text: text }) if text

      message blocks, stop_reason: "tool_use"
    end

    def message(content, stop_reason:)
      [ 200, { id: "msg_#{SecureRandom.hex(6)}", type: "message", role: "assistant", content: content,
               stop_reason: stop_reason, stop_sequence: nil, usage: USAGE } ]
    end

    def error(status, message, type: "api_error")
      [ status, { type: "error", error: { type: type, message: message } } ]
    end

    # The connection drops with nothing said, as when the network fails.
    def hang_up
      [ nil, nil ]
    end
  end

  # The body of every POST /v1/messages received, parsed, oldest first.
  attr_reader :requests
  # The API key each of them was asked with, in the same order.
  attr_reader :api_keys

  # Replies come from the queue first, then from the block, which is given the request's body.
  def initialize(port: 0, &script)
    @server = TCPServer.new("127.0.0.1", port)
    @script = script
    @replies = Queue.new
    @requests = []
    @api_keys = []
  end

  def port
    @server.addr[1]
  end

  # What RubyLLM's anthropic_api_base wants: the host, without /v1.
  def url
    "http://127.0.0.1:#{port}"
  end

  def reply_with(*replies)
    replies.each { |reply| @replies << reply }
    self
  end

  def start
    @thread = Thread.new { serve }
    self
  end

  def stop
    @thread&.kill
    @server.close
  end

  def serve
    loop { Thread.new(@server.accept) { |socket| handle socket } }
  end

  private
    def handle(socket)
      verb, path = socket.gets.to_s.split
      headers = headers_of(socket)
      body = socket.read(headers["content-length"].to_i)

      status, reply = verb == "POST" && path == "/v1/messages" ? answer(JSON.parse(body), headers["x-api-key"]) : self.class.error(404, "Not found")
      respond socket, status, JSON.generate(reply) if status
    ensure
      socket.close
    end

    def respond(socket, status, payload)
      socket.write "HTTP/1.1 #{status} #{status == 200 ? "OK" : "Error"}\r\n" \
        "Content-Type: application/json\r\nContent-Length: #{payload.bytesize}\r\nConnection: close\r\n\r\n#{payload}"
    end

    def headers_of(socket)
      headers = {}
      while (line = socket.gets) && !line.strip.empty?
        name, value = line.split(":", 2)
        headers[name.downcase] = value.to_s.strip
      end
      headers
    end

    def answer(request, api_key)
      @requests << request
      @api_keys << api_key
      status, reply = next_reply(request)

      [ status, status == 200 ? { model: request["model"] }.merge(reply) : reply ]
    end

    def next_reply(request)
      @replies.pop(true)
    rescue ThreadError
      @script ? @script.call(request) : self.class.error(500, "FakeAnthropic has no reply left for this request")
    end

  # The conversation served from the command line. What the person says is answered by calling
  # get_state, and a tool result by "Done." When what they said has the word "sound", it makes
  # one in between and paints it: get_state, create_sound, add_strokes, "Done." The SoundCloud
  # panel's Draft, which sends the facts of a piece and no tools, is answered with a title, a
  # description and tags made from those facts.
  class Demo
    SOUND = {
      name: "Fake pad",
      description: "Three long sine notes in D minor through a reverb.",
      instrument: { deviceId: "sine" },
      notes: [ { note: 50, atSec: 0, durSec: 10 }, { note: 57, atSec: 0.5, durSec: 10 }, { note: 65, atSec: 1, durSec: 10 } ],
      effects: [ { deviceId: "hall-reverb" } ],
      durationSec: 8, skipSec: 2, loop: true
    }.freeze

    def self.to_proc
      ->(request) { new(request).reply }
    end

    def initialize(request)
      @tools = Array(request["tools"]).map { |tool| tool["name"] }
      @messages = request["messages"].map { |message| blocks_of(message) }
    end

    def reply
      reply =
        if draft
          FakeAnthropic.text(JSON.generate(draft))
        elsif !tool_result? && tool?("get_state")
          FakeAnthropic.tool_use("get_state")
        elsif about_sound? && calls.last == "get_state" && tool?("create_sound")
          FakeAnthropic.tool_use("create_sound", SOUND, text: "Making a sound.")
        elsif about_sound? && calls.last == "create_sound" && made_sound && tool?("add_strokes")
          FakeAnthropic.tool_use("add_strokes", { strokes: [ { soundId: made_sound, startSec: 0, durationSec: 16 } ] })
        else
          FakeAnthropic.text("Done.")
        end

      puts "POST /v1/messages  last=#{tool_result? ? "tool_result" : "user"}  tools(#{@tools.size})  ->  #{described(reply)}"
      reply
    end

    private
      def blocks_of(message)
        message["content"].is_a?(Array) ? message["content"] : [ { "type" => "text", "text" => message["content"].to_s } ]
      end

      def tool?(name)
        @tools.include?(name)
      end

      def tool_result?
        @messages.last.any? { |block| block["type"] == "tool_result" }
      end

      # The exchange in progress: what the person last said, and everything since.
      def exchange
        @messages.drop(@messages.rindex { |blocks| blocks.all? { |block| block["type"] == "text" } } || 0)
      end

      def about_sound?
        exchange.first.filter_map { |block| block["text"] }.join(" ").match?(/\bsound\b/i)
      end

      def calls
        exchange.flatten.filter_map { |block| block["name"] if block["type"] == "tool_use" }
      end

      # The id create_sound answered with, or nil when it refused.
      def made_sound
        result = @messages.last.find { |block| block["type"] == "tool_result" }&.dig("content")
        text = result.is_a?(Array) ? result.filter_map { |part| part["text"] }.join : result.to_s

        JSON.parse(text)["soundId"]
      rescue JSON::ParserError, TypeError
        nil
      end

      # What Draft is answered with, or nil when this is not a draft: its one message is a JSON
      # document with the facts of the piece.
      def draft
        return @draft if defined?(@draft)

        @draft = @tools.empty? ? draft_from(JSON.parse(@messages.last.filter_map { |block| block["text"] }.join)) : nil
      rescue JSON::ParserError
        @draft = nil
      end

      def draft_from(piece)
        facts = piece.is_a?(Hash) && piece["facts"]
        return unless facts.is_a?(Hash)

        sounds = Array(facts["sounds"]).filter_map { |sound| sound["name"] if sound.is_a?(Hash) }
        made_of = [ *sounds, facts["instrument"] ].compact.join(", ")

        { title: facts["name"] || "#{made_of} in #{facts["key"]}",
          description: "A fake draft. #{made_of} in #{facts["key"]}, made in Ambient Town on #{facts["date"]}.",
          tags: [ "ambient", "fake draft", facts["key"].to_s.downcase ] }
      end

      def described(reply)
        reply.last[:content].map { |block| block[:type] == "tool_use" ? "tool_use #{block[:name]}" : block[:text].inspect }.join(" + ")
      end
  end
end

if $PROGRAM_NAME == __FILE__
  $stdout.sync = true
  fake = FakeAnthropic.new(port: Integer(ARGV.fetch(0, 4010)), &FakeAnthropic::Demo)

  puts "Fake Anthropic on #{fake.url}. Point Rails at it with:"
  puts "  ANTHROPIC_API_KEY=fake ANTHROPIC_API_BASE=#{fake.url} bin/dev"

  begin
    fake.serve
  rescue Interrupt
    puts
  end
end
