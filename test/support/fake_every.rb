# A stand-in for Every's sign-in (its authorize address, its token call and userinfo), so Sign
# in with Every can be exercised with no client and no network. It refuses what Every's
# sign-in refuses: a client or a return address it does not know, a code used twice or with
# the wrong verifier.
#
# In tests, point EVERY_SITE_BASE at it and steer it:
#
#   fake = FakeEvery.new(return_addresses: [ "http://www.example.com/every/callback" ]).start
#   fake.member = { user_id: 7, email: "member@example.com", name: "A Member" }   # who approves
#   fake.decline                     # the next visit to the authorize address says no
#   fake.refuse :token, 500          # the next token call, once; :userinfo the same
#   fake.stop
#
# By hand, it serves until interrupted, and is steered over HTTP:
#
#   ruby test/support/fake_every.rb 4030
#   EVERY_CLIENT_ID=fake EVERY_CLIENT_SECRET=fake EVERY_SITE_BASE=http://127.0.0.1:4030 AMBIENT_AUTO_LOGIN=false bin/dev
#   curl "http://127.0.0.1:4030/fake/member?id=8&email=someone@example.com&name=Someone"
#   curl "http://127.0.0.1:4030/fake/decline"
require "digest"
require "json"
require "securerandom"
require "socket"
require "uri"

class FakeEvery
  # Who approves at the authorize address until the stand-in is told otherwise.
  MEMBER = { user_id: 1, email: "member@example.com", name: "A Member" }.freeze

  ENDPOINTS = %i[ token userinfo ].freeze

  Request = Struct.new(:verb, :path, :query, :headers, :fields, keyword_init: true)

  # Every request received, oldest first, apart from the ones to /fake that steer the stand-in.
  attr_reader :requests

  # What userinfo answers for whoever approves next.
  attr_accessor :member

  def initialize(port: 0, log: nil, client_id: "test-client", client_secret: "test-secret", return_addresses: [])
    @server = TCPServer.new("127.0.0.1", port)
    @log = log
    @client_id, @client_secret = client_id, client_secret
    @return_addresses = return_addresses
    @member = MEMBER
    @requests = []
    @codes = {}
    @access_tokens = {}
    @declines = 0
    @failures = ENDPOINTS.to_h { |endpoint| [ endpoint, [] ] }
  end

  def url
    "http://127.0.0.1:#{@server.addr[1]}"
  end

  def decline
    @declines += 1
    self
  end

  def refuse(endpoint, status)
    @failures.fetch(endpoint) << [ status, { error: "The stand-in was told to refuse this." } ]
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
      request = read_request(socket) or return
      status, reply, headers = answer(request)
      @log&.puts "#{request.verb} #{request.path}  ->  #{status}"
      respond socket, status, reply, headers.to_h
    rescue SystemCallError, IOError
      # The caller went away first.
    ensure
      socket.close
    end

    def answer(request)
      return steer(request) if request.path.start_with?("/fake/")
      @requests << request

      case [ request.verb, request.path ]
      in [ "GET", "/oauth/authorize" ] then authorize(request.query)
      in [ "POST", "/oauth/token" ] then @failures[:token].shift || token(request.fields)
      in [ "GET", "/oauth/userinfo" ] then @failures[:userinfo].shift || userinfo(request)
      else [ 404, { error: "Not found" } ]
      end
    end

    # GET /fake/member?id=...&email=...&name=... and /fake/decline
    def steer(request)
      case request.path
      when "/fake/member"
        self.member = { user_id: Integer(request.query.fetch("id", 1)), email: request.query["email"].to_s, name: request.query["name"] }
      when "/fake/decline" then decline
      else return [ 404, { error: "Not found" } ]
      end
      [ 200, { done: request.path.delete_prefix("/fake/") } ]
    end

    # The member approves at once, or says no: straight back to where the site asked, with a
    # code and its state or with an error. A return address the client was not registered
    # with gets an error on the spot and no redirect.
    def authorize(query)
      if query["client_id"] != @client_id
        return [ 401, { error: "invalid_client" } ]
      elsif !@return_addresses.include?(query["redirect_uri"])
        return [ 400, { error: "invalid_redirect_uri" } ]
      elsif query["response_type"] != "code" || query["code_challenge_method"] != "S256" || query["code_challenge"].to_s.empty?
        return [ 400, { error: "invalid_request" } ]
      end

      back = URI(query["redirect_uri"])

      if @declines.positive?
        @declines -= 1
        answer = { error: "access_denied" }
      else
        code = "code-#{SecureRandom.hex(8)}"
        @codes[code] = { asked: query.slice("redirect_uri", "code_challenge"), member: member }
        answer = { code: code }
      end

      back.query = URI.encode_www_form(answer.to_a << [ "state", query["state"] ])
      [ 302, {}, { "Location" => back.to_s } ]
    end

    # The client is confidential: the call carries its id and its secret. A code works once,
    # for the address it was asked from, and for whoever holds the verifier behind its challenge.
    def token(grant)
      unless grant["client_id"] == @client_id && grant["client_secret"] == @client_secret
        return [ 401, { error: "invalid_client" } ]
      end

      issued = @codes.delete(grant["code"])
      asked = { "redirect_uri" => grant["redirect_uri"], "code_challenge" => challenge_for(grant["code_verifier"].to_s) }

      if grant["grant_type"] == "authorization_code" && issued && issued[:asked] == asked
        access_token = "access-#{SecureRandom.hex(8)}"
        @access_tokens[access_token] = issued[:member]
        [ 200, { access_token: access_token, token_type: "Bearer", scope: "basic_profile" } ]
      else
        [ 400, { error: "invalid_grant" } ]
      end
    end

    # PKCE's S256: the verifier's SHA-256 in URL-safe Base64 without padding.
    def challenge_for(verifier)
      [ Digest::SHA256.digest(verifier) ].pack("m0").tr("+/", "-_").delete("=")
    end

    def userinfo(request)
      token = request.headers["authorization"].to_s[/\ABearer (.+)\z/, 1]
      return [ 401, { error: "invalid_token" } ] unless @access_tokens.key?(token)

      [ 200, @access_tokens[token] ]
    end

    def read_request(socket)
      verb, target = socket.gets.to_s.split
      return unless target

      headers = {}
      while (line = socket.gets) && !line.strip.empty?
        name, value = line.split(":", 2)
        headers[name.downcase] = value.strip
      end
      body = socket.read(headers["content-length"].to_i).to_s
      fields = headers["content-type"].to_s.start_with?("application/x-www-form-urlencoded") ? URI.decode_www_form(body).to_h : {}
      path, query = target.split("?", 2)

      Request.new(verb: verb, path: URI.decode_uri_component(path), query: URI.decode_www_form(query.to_s).to_h, headers: headers, fields: fields)
    end

    def respond(socket, status, reply, headers)
      payload = JSON.generate(reply)
      lines = { "Content-Type" => "application/json; charset=utf-8", "Content-Length" => payload.bytesize, "Connection" => "close" }
        .merge(headers).map { |name, value| "#{name}: #{value}\r\n" }

      socket.write "HTTP/1.1 #{status} #{status < 400 ? "OK" : "Error"}\r\n#{lines.join}\r\n#{payload}"
    end
end

if $PROGRAM_NAME == __FILE__
  $stdout.sync = true
  port = Integer(ARGV.fetch(0, 4030))
  return_addresses = %w[ http://localhost:3000/every/callback http://127.0.0.1:3000/every/callback ] + ARGV.drop(1)
  fake = FakeEvery.new(port: port, log: $stdout, client_id: "fake", client_secret: "fake", return_addresses: return_addresses)

  puts "Fake Every on #{fake.url}. Point Rails at it with:"
  puts "  EVERY_CLIENT_ID=fake EVERY_CLIENT_SECRET=fake EVERY_SITE_BASE=#{fake.url} AMBIENT_AUTO_LOGIN=false bin/dev"
  puts "#{FakeEvery::MEMBER[:email]} signs in. Have someone else sign in, or the next one decline, with:"
  puts "  curl \"#{fake.url}/fake/member?id=8&email=someone@example.com&name=Someone\""
  puts "  curl \"#{fake.url}/fake/decline\""

  begin
    fake.serve
  rescue Interrupt
    puts
  end
end
