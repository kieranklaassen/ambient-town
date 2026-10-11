# A stand-in for Every: the two calls of its products API the door makes, and its sign-in (the
# authorize address, the token call and userinfo), so the door can be exercised with no key,
# no client and no network. It refuses what Every's code refuses, and it remembers the
# accounts it made, so an address it made is known afterwards.
#
# In tests, point both of Every's base URLs at it and read back what it was sent:
#
#   fake = FakeEvery.new(return_addresses: [ "http://www.example.com/every/callback" ]).start
#   fake.know "member@example.com"                        # an address Every already holds
#   fake.member = "member@example.com"                    # who approves at the authorize address
#   fake.refuse :create, 403, "Email could not be verified"   # the next POST /api/v1/users, once
#   fake.hang_up_on :lookup                               # the next lookup, once
#   fake.say_nothing_on :create                           # takes the next one and never answers
#   fake.garble :userinfo                                 # a yes that is not JSON; garble :create, 500 a no
#   fake.decline                                          # the next visit to the authorize address
#   ...
#   fake.requests.last.json["user"]
#   fake.accounts["new@example.com"][:tags]
#   fake.stop
#
# By hand, it serves until interrupted. The return addresses it accepts are /every/callback on
# localhost:3000 and 127.0.0.1:3000, and any others named after the port:
#
#   ruby test/support/fake_every.rb 4030
#   EVERY_API_KEY=fake EVERY_CLIENT_ID=fake EVERY_CLIENT_SECRET=fake \
#     EVERY_API_BASE=http://127.0.0.1:4030 EVERY_SITE_BASE=http://127.0.0.1:4030 \
#     EARLY_ACCESS_PASSWORD="let me in" bin/dev
#
# and is told what to do over HTTP. Each of the first five applies to the next such request only:
#
#   curl "http://127.0.0.1:4030/fake/refuse?on=lookup&status=500"
#   curl "http://127.0.0.1:4030/fake/hang_up?on=create"
#   curl "http://127.0.0.1:4030/fake/garble?on=userinfo"
#   curl "http://127.0.0.1:4030/fake/say_nothing?on=create"
#   curl "http://127.0.0.1:4030/fake/decline"
#   curl "http://127.0.0.1:4030/fake/know?email=someone@example.com"
#   curl "http://127.0.0.1:4030/fake/member?email=someone@example.com"
require "digest"
require "json"
require "securerandom"
require "socket"
require "uri"

class FakeEvery
  # Who approves at the authorize address until the stand-in is told otherwise.
  MEMBER = "member@example.com"

  EXPIRES_IN = 30 * 24 * 60 * 60

  # Every's own check of an address, which Ruby carries: the stand-in needs nothing else.
  ADDRESS = URI::MailTo::EMAIL_REGEXP

  # What can be told to fail: the lookup, the account-making call, the token call and userinfo.
  ENDPOINTS = %i[ lookup create token userinfo ].freeze

  Request = Struct.new(:verb, :path, :query, :headers, :fields, :json, keyword_init: true)

  class << self
    # The body Every's products API refuses with.
    def error(status, message)
      [ status, { error: message } ]
    end

    # The connection drops with nothing said, as when the network fails.
    def hang_up
      [ nil, nil ]
    end

    # An answer whose body is not JSON, as a proxy in front of Every might give: a yes, or
    # with another status its error page.
    def garbled(status = 200)
      [ status, "<html>Every is having a moment.</html>" ]
    end

    # The request is taken and nothing is said, for as long as the caller waits.
    def silence
      [ :silent, nil ]
    end
  end

  # Every request received, oldest first, apart from the ones to /fake that steer the stand-in.
  attr_reader :requests

  # The accounts it holds, by address in lower case. One it made says so and has the tags it
  # was sent under `attribution`, the only place Every reads them from.
  attr_reader :accounts

  # The address that approves at the authorize address. Nil is a member whose userinfo has none.
  attr_accessor :member

  # Given somewhere to write, it prints a line for each request.
  def initialize(port: 0, log: nil, api_key: "test-key", client_id: "test-client", client_secret: "test-secret",
                 return_addresses: [])
    @server = TCPServer.new("127.0.0.1", port)
    @log = log
    @api_key, @client_id, @client_secret = api_key, client_id, client_secret
    @return_addresses = return_addresses
    @member = MEMBER
    @requests = []
    @accounts = {}
    @codes = {}
    @access_tokens = {}
    @declines = 0
    @failures = ENDPOINTS.to_h { |endpoint| [ endpoint, [] ] }
  end

  def port
    @server.addr[1]
  end

  # Both EVERY_API_BASE and EVERY_SITE_BASE.
  def url
    "http://127.0.0.1:#{port}"
  end

  # An address Every already holds, which the site did not make.
  def know(email_address)
    @accounts[email_address.downcase] ||= { made: false, tags: {} }
    self
  end

  def refuse(endpoint, status, message = "The stand-in was told to refuse this.")
    @failures.fetch(endpoint) << self.class.error(status, message)
    self
  end

  def hang_up_on(endpoint)
    @failures.fetch(endpoint) << self.class.hang_up
    self
  end

  def garble(endpoint, status = 200)
    @failures.fetch(endpoint) << self.class.garbled(status)
    self
  end

  def say_nothing_on(endpoint)
    @failures.fetch(endpoint) << self.class.silence
    self
  end

  # The next visitor to the authorize address says no.
  def decline
    @declines += 1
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

      @log&.puts "#{request.verb} #{request.path}  ->  #{status || "hung up"}"

      if status == :silent
        socket.read # until the caller gives up and closes
      elsif status
        respond socket, status, reply, headers.to_h
      end
    rescue SystemCallError, IOError
      # The caller went away first.
    ensure
      socket.close
    end

    def answer(request)
      return steer(request) if request.path.start_with?("/fake/")
      @requests << request

      case [ request.verb, request.path ]
      in [ "POST", "/api/v1/users/verify_user" ] then with_key(request) { told(:lookup) || lookup(request.json) }
      in [ "POST", "/api/v1/users" ] then with_key(request) { told(:create) || create(request.json) }
      in [ "GET", "/oauth/authorize" ] then authorize(request.query)
      in [ "POST", "/oauth/token" ] then told(:token) || token(request.fields)
      in [ "GET", "/oauth/userinfo" ] then told(:userinfo) || userinfo(request)
      else self.class.error(404, "Not found")
      end
    end

    def told(endpoint)
      @failures.fetch(endpoint).shift
    end

    # GET /fake/refuse?on=lookup&status=500&message=..., /fake/hang_up?on=create,
    # /fake/garble?on=userinfo, /fake/say_nothing?on=create, /fake/decline, /fake/know?email=...
    # and /fake/member?email=...
    def steer(request)
      endpoint = request.query["on"].to_s.to_sym
      email = request.query["email"].to_s

      case request.path
      when "/fake/refuse", "/fake/hang_up", "/fake/garble", "/fake/say_nothing"
        return self.class.error(404, "Nothing called #{endpoint} can be told to fail") unless ENDPOINTS.include?(endpoint)
      when "/fake/know", "/fake/member"
        return self.class.error(422, "Name an address with email=") if email.empty?
      end

      case request.path
      when "/fake/refuse" then refuse(endpoint, Integer(request.query.fetch("status", 500)), *request.query["message"])
      when "/fake/hang_up" then hang_up_on(endpoint)
      when "/fake/garble" then garble(endpoint, Integer(request.query.fetch("status", 200)))
      when "/fake/say_nothing" then say_nothing_on(endpoint)
      when "/fake/decline" then decline
      when "/fake/know" then know(email)
      when "/fake/member" then self.member = email
      else return self.class.error(404, "Not found")
      end

      [ 200, { done: request.path.delete_prefix("/fake/"), **request.query.slice("on", "email").transform_keys(&:to_sym) } ]
    end

    # Every's products API takes a product's key in X-API-Key, and says which of the two is wrong.
    def with_key(request)
      key = request.headers["x-api-key"].to_s

      if key.strip.empty?
        self.class.error(401, "X-API-Key header must be a non-empty string")
      elsif key != @api_key
        self.class.error(401, "Invalid API key")
      else
        yield
      end
    end

    # POST /api/v1/users/verify_user reads the address at the top of the body.
    def lookup(body)
      email = body["email"].to_s.strip

      if email.empty?
        [ 422, { error: "Missing required parameters", details: { email: "Required field" } } ]
      elsif !email.match?(ADDRESS)
        [ 422, { error: "Invalid email format", details: { email: "Must be a valid email address" } } ]
      elsif @accounts.key?(email.downcase)
        [ 200, { email: email.downcase, subscriber: false } ]
      else
        [ 404, { error: "User not found", details: { email: "No user found with this email address" } } ]
      end
    end

    # POST /api/v1/users reads the address under `user`, and the tags under `attribution` and
    # nowhere else. A failure to save is a 500 with the model's sentence.
    def create(body)
      user = body["user"]
      return self.class.error(400, "param is missing or the value is empty: user") unless user.is_a?(Hash) && !user.empty?

      email = user["email"].to_s

      if !email.match?(ADDRESS)
        self.class.error(500, email.empty? ? "Email can't be blank and Email is invalid" : "Email is invalid")
      elsif @accounts.key?(email.downcase)
        self.class.error(500, "Email has already been taken")
      else
        @accounts[email.downcase] = { made: true, tags: tags_in(body["attribution"]) }
        [ 200, { user: { id: @accounts.size, email: email }, token: "session-#{SecureRandom.hex(8)}",
                 token_type: "Bearer", expires_at: (Time.now + EXPIRES_IN).utc.strftime("%FT%TZ") } ]
      end
    end

    def tags_in(attribution)
      attribution.is_a?(Hash) ? attribution.select { |name, _| name.start_with?("utm_") }.transform_keys(&:to_sym) : {}
    end

    # The member approves at once, or says no: straight back to where the site asked, with a
    # code and its state or with an error. A return address the client was not registered
    # with gets an error on the spot and no redirect.
    def authorize(query)
      if query["client_id"] != @client_id
        return [ 401, { error: "invalid_client", error_description: "Client authentication failed." } ]
      elsif !@return_addresses.include?(query["redirect_uri"])
        return [ 400, { error: "invalid_redirect_uri", error_description: "The requested redirect uri is malformed or doesn't match client redirect URI." } ]
      elsif query["response_type"] != "code" || query["code_challenge_method"] != "S256" || query["code_challenge"].to_s.empty?
        return [ 400, { error: "invalid_request", error_description: "The request is missing a required parameter." } ]
      end

      back = URI(query["redirect_uri"])

      if @declines.positive?
        @declines -= 1
        answer = { error: "access_denied", error_description: "The resource owner or authorization server denied the request." }
      else
        code = "code-#{SecureRandom.hex(8)}"
        @codes[code] = { asked: query.slice("redirect_uri", "code_challenge"), member: member }
        answer = { code: code }
      end

      back.query = URI.encode_www_form(URI.decode_www_form(back.query.to_s) + answer.to_a << [ "state", query["state"] ])
      [ 302, {}, { "Location" => back.to_s } ]
    end

    # The client is confidential: the call carries its id and its secret. A code works once,
    # for the address it was asked from, and for whoever holds the verifier behind its challenge.
    def token(grant)
      unless grant["client_id"] == @client_id && grant["client_secret"] == @client_secret
        return [ 401, { error: "invalid_client", error_description: "Client authentication failed." } ]
      end

      issued = @codes.delete(grant["code"])
      asked = { "redirect_uri" => grant["redirect_uri"], "code_challenge" => challenge_for(grant["code_verifier"].to_s) }

      if grant["grant_type"] == "authorization_code" && issued && issued[:asked] == asked
        access_token = "access-#{SecureRandom.hex(8)}"
        @access_tokens[access_token] = issued[:member]
        [ 200, { access_token: access_token, token_type: "Bearer", expires_in: EXPIRES_IN,
                 refresh_token: "refresh-#{SecureRandom.hex(8)}", scope: "basic_profile", created_at: Time.now.to_i } ]
      else
        [ 400, { error: "invalid_grant", error_description: "The provided authorization grant is invalid." } ]
      end
    end

    # PKCE's S256: the verifier's SHA-256 in URL-safe Base64 without padding.
    def challenge_for(verifier)
      [ Digest::SHA256.digest(verifier) ].pack("m0").tr("+/", "-_").delete("=")
    end

    def userinfo(request)
      token = request.headers["authorization"].to_s[/\ABearer (.+)\z/, 1]
      return [ 401, { error: "invalid_token", error_description: "The access token is invalid." } ] unless @access_tokens.key?(token)

      [ 200, { user_id: 1, email: @access_tokens[token], name: "A Member" } ]
    end

    def read_request(socket)
      verb, target = socket.gets.to_s.split
      return unless target

      headers = read_headers(socket)
      fields, json = parse(socket.read(headers["content-length"].to_i), headers["content-type"].to_s)
      path, query = target.split("?", 2)

      Request.new(verb: verb, path: URI.decode_uri_component(path), query: URI.decode_www_form(query.to_s).to_h,
        headers: headers, fields: fields, json: json)
    end

    # Names in lower case, since HTTP does not care how they are written.
    def read_headers(socket)
      headers = {}
      while (line = socket.gets) && !line.strip.empty?
        name, value = line.split(":", 2)
        headers[name.downcase] = value.strip
      end
      headers
    end

    # The fields of a form, or the object in a JSON body. Whatever is neither is empty.
    def parse(body, content_type)
      case content_type
      when %r{\Aapplication/x-www-form-urlencoded} then [ URI.decode_www_form(body.to_s).to_h, {} ]
      when %r{\Aapplication/json} then [ {}, object_in(body) ]
      else [ {}, {} ]
      end
    end

    def object_in(body)
      parsed = JSON.parse(body.to_s)
      parsed.is_a?(Hash) ? parsed : {}
    rescue JSON::ParserError
      {}
    end

    def respond(socket, status, reply, headers)
      payload = reply.is_a?(String) ? reply : JSON.generate(reply)
      type = reply.is_a?(String) ? "text/html; charset=utf-8" : "application/json; charset=utf-8"
      lines = { "Content-Type" => type, "Content-Length" => payload.bytesize, "Connection" => "close" }
        .merge(headers).map { |name, value| "#{name}: #{value}\r\n" }

      socket.write "HTTP/1.1 #{status} #{status < 400 ? "OK" : "Error"}\r\n#{lines.join}\r\n#{payload}"
    end
end

if $PROGRAM_NAME == __FILE__
  $stdout.sync = true
  port = Integer(ARGV.fetch(0, 4030))
  return_addresses = %w[ http://localhost:3000/every/callback http://127.0.0.1:3000/every/callback ] + ARGV.drop(1)
  fake = FakeEvery.new(port: port, log: $stdout, api_key: "fake", client_id: "fake", client_secret: "fake",
    return_addresses: return_addresses)

  puts "Fake Every on #{fake.url}. Point Rails at it with:"
  puts "  EVERY_API_KEY=fake EVERY_CLIENT_ID=fake EVERY_CLIENT_SECRET=fake EVERY_API_BASE=#{fake.url} EVERY_SITE_BASE=#{fake.url} EARLY_ACCESS_PASSWORD=\"let me in\" bin/dev"
  puts "It sends a browser back to: #{return_addresses.join(", ")}"
  puts "#{FakeEvery::MEMBER} signs in. Have someone else sign in, or the next one decline, with:"
  puts "  curl \"#{fake.url}/fake/member?email=someone@example.com\""
  puts "  curl \"#{fake.url}/fake/decline\""

  begin
    fake.serve
  rescue Interrupt
    puts
  end
end
