# A stand-in for SoundCloud: its consent page, its token endpoint and the three API calls the app
# makes, so connecting and uploading can be exercised with no account and no network.
#
# In tests, point both of SoundCloud's base URLs at it and read back what it was sent:
#
#   fake = FakeSoundcloud.new.start
#   tokens = fake.issue_tokens                           # as if the owner had already approved
#   fake.refuse :track, 422, "The title is too long."    # the next POST /tracks, once
#   fake.hang_up_on :cover                               # the next PUT /tracks/:urn, once
#   ...
#   fake.requests.last.fields["track[sharing]"]
#   fake.requests.last.files["track[asset_data]"].body
#   fake.tracks.last[:sharing]
#   fake.stop
#
# By hand, it serves until interrupted:
#
#   ruby test/support/fake_soundcloud.rb 4020
#   SOUNDCLOUD_CLIENT_ID=fake SOUNDCLOUD_CLIENT_SECRET=fake \
#     SOUNDCLOUD_API_BASE=http://127.0.0.1:4020 SOUNDCLOUD_AUTH_BASE=http://127.0.0.1:4020 bin/dev
#
# and is told what to fail over HTTP. Each applies to the next such request only:
#
#   curl "http://127.0.0.1:4020/fake/refuse?on=cover&status=422"
#   curl "http://127.0.0.1:4020/fake/hang_up?on=track"
require "digest"
require "json"
require "securerandom"
require "socket"
require "uri"

class FakeSoundcloud
  ACCOUNT = { urn: "soundcloud:users:1", username: "fake-artist", permalink_url: "https://soundcloud.com/fake-artist",
              quota: { unlimited_upload_quota: false, upload_seconds_used: 0, upload_seconds_left: 10_800 } }.freeze

  EXPIRES_IN = 3600

  # What can be told to fail: the token endpoint, GET /me, POST /tracks and PUT /tracks/:urn.
  ENDPOINTS = %i[ token me track cover ].freeze

  Request = Struct.new(:verb, :path, :query, :headers, :fields, :files, keyword_init: true)
  Upload = Struct.new(:filename, :content_type, :body, keyword_init: true)

  class << self
    # SoundCloud's error body.
    def error(status, message)
      [ status, { code: status, message: message, link: "https://developers.soundcloud.com/docs/api/explorer/open-api" } ]
    end

    # The connection drops with nothing said, as when the network fails.
    def hang_up
      [ nil, nil ]
    end
  end

  # Every request received, oldest first, apart from the ones to /fake that steer the stand-in.
  attr_reader :requests

  # The tracks it holds, oldest first, as they stand after any update.
  attr_reader :tracks

  # Given somewhere to write, it prints a line for each request.
  def initialize(port: 0, log: nil)
    @server = TCPServer.new("127.0.0.1", port)
    @log = log
    @requests = []
    @tracks = []
    @codes = {}
    @access_tokens = []
    @refresh_tokens = []
    @failures = ENDPOINTS.to_h { |endpoint| [ endpoint, [] ] }
  end

  def port
    @server.addr[1]
  end

  # Both SOUNDCLOUD_API_BASE and SOUNDCLOUD_AUTH_BASE.
  def url
    "http://127.0.0.1:#{port}"
  end

  # A token pair this stand-in accepts, as the token endpoint hands out. The refresh token works once.
  def issue_tokens
    { access_token: "access-#{SecureRandom.hex(8)}", refresh_token: "refresh-#{SecureRandom.hex(8)}",
      expires_in: EXPIRES_IN, token_type: "bearer", scope: "" }.tap do |tokens|
      @access_tokens << tokens[:access_token]
      @refresh_tokens << tokens[:refresh_token]
    end
  end

  def refuse(endpoint, status, message = "The stand-in was told to refuse this.")
    @failures.fetch(endpoint) << self.class.error(status, message)
    self
  end

  def hang_up_on(endpoint)
    @failures.fetch(endpoint) << self.class.hang_up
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
      respond socket, status, reply, headers.to_h if status
    ensure
      socket.close
    end

    def answer(request)
      return steer(request) if request.path.start_with?("/fake/")
      @requests << request

      case [ request.verb, request.path ]
      in [ "GET", "/authorize" ] then authorize(request)
      in [ "POST", "/oauth/token" ] then told(:token) || token(request.fields)
      in [ "GET", "/me" ] then told(:me) || signed_in(request) { [ 200, ACCOUNT ] }
      in [ "POST", "/tracks" ] then told(:track) || signed_in(request) { create_track(request) }
      in [ "PUT", %r{\A/tracks/.} ] then told(:cover) || signed_in(request) { update_track(request) }
      else self.class.error(404, "Not found")
      end
    end

    def told(endpoint)
      @failures.fetch(endpoint).shift
    end

    # GET /fake/refuse?on=cover&status=422&message=... and GET /fake/hang_up?on=track
    def steer(request)
      endpoint = request.query["on"].to_s.to_sym
      return self.class.error(404, "Nothing called #{endpoint} can be told to fail") unless ENDPOINTS.include?(endpoint)

      case request.path
      when "/fake/refuse" then refuse(endpoint, Integer(request.query.fetch("status", 422)), *request.query["message"])
      when "/fake/hang_up" then hang_up_on(endpoint)
      else return self.class.error(404, "Not found")
      end

      [ 200, { next: endpoint, will: request.path.delete_prefix("/fake/") } ]
    end

    # The owner approves at once: straight back to where the app asked, with a code and its state.
    def authorize(request)
      code = "code-#{SecureRandom.hex(8)}"
      @codes[code] = request.query.slice("redirect_uri", "code_challenge")

      back = URI(request.query.fetch("redirect_uri"))
      back.query = URI.encode_www_form(URI.decode_www_form(back.query.to_s) << [ "code", code ] << [ "state", request.query["state"] ])
      [ 302, {}, { "Location" => back.to_s } ]
    end

    def token(grant)
      granted =
        case grant["grant_type"]
        when "authorization_code" then redeem_code(grant)
        when "refresh_token" then @refresh_tokens.delete(grant["refresh_token"])
        end

      granted ? [ 200, issue_tokens ] : self.class.error(400, "invalid_grant")
    end

    # A code works once, for the address it was asked from, and for whoever holds the verifier
    # behind the challenge it was asked with.
    def redeem_code(grant)
      asked = @codes.delete(grant["code"])
      asked == { "redirect_uri" => grant["redirect_uri"], "code_challenge" => challenge_for(grant["code_verifier"].to_s) }
    end

    # PKCE's S256: the verifier's SHA-256 in URL-safe Base64 without padding.
    def challenge_for(verifier)
      [ Digest::SHA256.digest(verifier) ].pack("m0").tr("+/", "-_").delete("=")
    end

    def signed_in(request)
      token = request.headers["authorization"].to_s[/\AOAuth (.+)\z/, 1]
      @access_tokens.include?(token) ? yield : self.class.error(401, "A valid access token is required.")
    end

    def create_track(request)
      number = @tracks.size + 1
      track = { urn: "soundcloud:tracks:#{number}", permalink_url: "#{ACCOUNT[:permalink_url]}/track-#{number}",
                artwork_url: nil }.merge(track_fields(request))

      @tracks << track
      [ 201, track ]
    end

    def update_track(request)
      track = @tracks.find { |held| held[:urn] == request.path.delete_prefix("/tracks/") }
      return self.class.error(404, "Not found") unless track

      track.merge!(track_fields(request))
      track[:artwork_url] = "#{track[:permalink_url]}/artwork.jpg" if request.files.key?("track[artwork_data]")
      [ 200, track ]
    end

    # A field left out takes the default SoundCloud's specification gives it, on an update too:
    # a track is public and downloadable unless the request says otherwise.
    def track_fields(request)
      fields = request.fields
      { title: fields["track[title]"], description: fields["track[description]"], tag_list: fields["track[tag_list]"],
        genre: fields["track[genre]"] }.compact.merge(
          sharing: fields.fetch("track[sharing]", "public"),
          downloadable: fields.fetch("track[downloadable]", "true") == "true")
    end

    def read_request(socket)
      verb, target = socket.gets.to_s.split
      return unless target

      headers = read_headers(socket)
      fields, files = parse(socket.read(headers["content-length"].to_i), headers["content-type"].to_s)
      path, query = target.split("?", 2)

      Request.new(verb: verb, path: URI.decode_uri_component(path), query: URI.decode_www_form(query.to_s).to_h,
        headers: headers, fields: fields, files: files)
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

    # The fields of a form, and the files of a multipart one.
    def parse(body, content_type)
      case content_type
      when %r{\Amultipart/form-data;.*boundary="?([^";]+)} then parse_multipart(body, $1)
      when %r{\Aapplication/x-www-form-urlencoded} then [ URI.decode_www_form(body).to_h, {} ]
      else [ {}, {} ]
      end
    end

    def parse_multipart(body, boundary)
      fields, files = {}, {}

      body.split("--#{boundary}")[1...-1].each do |part|
        head, content = part.delete_prefix("\r\n").delete_suffix("\r\n").split("\r\n\r\n", 2)
        name = head[/\bname="([^"]*)"/, 1]

        if (filename = head[/\bfilename="([^"]*)"/, 1])
          files[name] = Upload.new(filename: filename, content_type: head[/^Content-Type: *(.+)$/i, 1]&.strip, body: content.to_s)
        else
          fields[name] = content.to_s.force_encoding(Encoding::UTF_8)
        end
      end

      [ fields, files ]
    end

    def respond(socket, status, reply, headers)
      payload = JSON.generate(reply)
      lines = { "Content-Type" => "application/json; charset=utf-8", "Content-Length" => payload.bytesize,
                "Connection" => "close" }.merge(headers).map { |name, value| "#{name}: #{value}\r\n" }

      socket.write "HTTP/1.1 #{status} #{status < 400 ? "OK" : "Error"}\r\n#{lines.join}\r\n#{payload}"
    end
end

if $PROGRAM_NAME == __FILE__
  $stdout.sync = true
  fake = FakeSoundcloud.new(port: Integer(ARGV.fetch(0, 4020)), log: $stdout)

  puts "Fake SoundCloud on #{fake.url}. Point Rails at it with:"
  puts "  SOUNDCLOUD_CLIENT_ID=fake SOUNDCLOUD_CLIENT_SECRET=fake SOUNDCLOUD_API_BASE=#{fake.url} SOUNDCLOUD_AUTH_BASE=#{fake.url} bin/dev"
  puts "Make the next cover be refused with:"
  puts "  curl \"#{fake.url}/fake/refuse?on=cover&status=422\""

  begin
    fake.serve
  rescue Interrupt
    puts
  end
end
