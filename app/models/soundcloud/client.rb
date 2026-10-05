require "net/http"

# Speaks to SoundCloud over HTTP: the sign-in's address and its token calls, then what is done as
# the signed-in account. However a call goes wrong, it is raised as one of Soundcloud's errors.
class Soundcloud::Client
  ACCEPT = "application/json; charset=utf-8"

  # Seconds. The write and read limits are on one silence, not on how long a whole upload takes.
  OPEN_TIMEOUT = 10
  WRITE_TIMEOUT = 60
  READ_TIMEOUT = 120

  # How a connection fails to open, or is lost once it is open.
  DROPPED = [ SystemCallError, SocketError, IOError, Timeout::Error, OpenSSL::SSL::SSLError,
              Net::ProtocolError, Net::HTTPBadResponse ].freeze

  # SoundCloud's explanation of a refusal is shown to the owner, so it is kept to a sentence.
  MESSAGE_LIMIT = 200

  # Every track goes up under this genre.
  GENRE = "Ambient"

  # What the page exports and draws: a WAV or an MP3, told apart by the file's extension, and a JPEG.
  AUDIO_TYPES = { ".wav" => "audio/wav", ".mp3" => "audio/mpeg" }.freeze
  COVER = { filename: "cover.jpg", content_type: "image/jpeg" }.freeze

  Tokens = Data.define(:access_token, :refresh_token, :expires_at)
  Account = Data.define(:urn, :username, :permalink_url)
  Track = Data.define(:urn, :permalink_url)

  # The token calls and the authorize address need no access token. Everything else does.
  def initialize(access_token: nil)
    @access_token = access_token
  end

  # Where the owner approves the app. SoundCloud requires PKCE: it is shown a hash of the
  # verifier here, and the verifier itself when the code is exchanged.
  def authorize_url(redirect_uri:, state:, verifier:)
    query = { client_id: Soundcloud.client_id, redirect_uri: redirect_uri, response_type: "code",
              code_challenge: Base64.urlsafe_encode64(Digest::SHA256.digest(verifier), padding: false),
              code_challenge_method: "S256", state: state }

    "#{Soundcloud.auth_base}/authorize?#{query.to_query}"
  end

  def exchange(code:, verifier:, redirect_uri:)
    tokens_for grant_type: "authorization_code", redirect_uri: redirect_uri, code_verifier: verifier, code: code
  end

  # A refresh token works once: the pair returned replaces the one it came from.
  def refresh(refresh_token:, redirect_uri:)
    tokens_for grant_type: "refresh_token", redirect_uri: redirect_uri, refresh_token: refresh_token
  end

  def me
    account = answer_to(api_request(Net::HTTP::Get, "/me"))
    Account.new(urn: account["urn"], username: account["username"], permalink_url: account["permalink_url"])
  end

  # Sends the file at the path as a new track, straight from disk. A block is told how many
  # bytes of the request have left, each time more of them go.
  def create_track(path:, title:, description:, tags:, sharing:, &progress)
    File.open(path, "rb") do |audio|
      form = Soundcloud::Multipart.new({ "track[title]" => title, "track[description]" => description,
        "track[tag_list]" => tag_list(tags), "track[genre]" => GENRE, **exposure(sharing),
        "track[asset_data]" => audio_part(audio, File.extname(path)) }, &progress)

      track = answer_to(form_request(Net::HTTP::Post, "/tracks", form))
      Track.new(urn: track["urn"], permalink_url: track["permalink_url"])
    end
  end

  # The image is the JPEG's bytes. The track's sharing goes along because SoundCloud's
  # specification does not say that an update leaves alone what it does not mention.
  def set_cover(urn:, image:, sharing:)
    form = Soundcloud::Multipart.new({ **exposure(sharing),
      "track[artwork_data]" => Soundcloud::Multipart::Upload.new(io: StringIO.new(image), **COVER) })

    accepted form_request(Net::HTTP::Put, "/tracks/#{urn}", form)
    nil
  end

  private
    # The file as the form's part. SoundCloud is told what it is by the name and the type.
    def audio_part(io, extension)
      Soundcloud::Multipart::Upload.new(io: io, filename: "track#{extension}", content_type: AUDIO_TYPES.fetch(extension))
    end

    # Who may hear the track, and that nobody may take the file. A field left out or left empty
    # would get SoundCloud's default, public and downloadable, so only the word public is public.
    def exposure(sharing)
      { "track[sharing]" => sharing.to_s == "public" ? "public" : "private", "track[downloadable]" => "false" }
    end

    # SoundCloud's tag_list: tags apart by spaces, a tag of several words in double quotes.
    def tag_list(tags)
      tags.map { |tag| tag.delete('"') }.map { |tag| tag.match?(/\s/) ? %("#{tag}") : tag }.join(" ")
    end

    def tokens_for(grant)
      request = Net::HTTP::Post.new(URI("#{Soundcloud.auth_base}/oauth/token"), "Accept" => ACCEPT)
      request.form_data = grant.merge(client_id: Soundcloud.client_id, client_secret: Soundcloud.client_secret)

      # A code or a refresh token SoundCloud will not take is answered with 400, invalid_grant.
      granted = answer_to(request, unauthorized: [ 400, 401 ])

      Tokens.new(access_token: granted.fetch("access_token"), refresh_token: granted.fetch("refresh_token"),
        expires_at: granted["expires_in"].to_i.seconds.from_now)
    rescue JSON::ParserError, KeyError, TypeError, NoMethodError
      # A yes with no pair of tokens in it to read: there is nothing to sign in with, and no
      # track was asked for. It ends as a call to SoundCloud that went wrong, like any other.
      raise Soundcloud::Error, "SoundCloud's answer to the sign-in could not be read."
    end

    def api_request(verb, path)
      verb.new(URI("#{Soundcloud.api_base}#{path}"), "Authorization" => "OAuth #{@access_token}", "Accept" => ACCEPT)
    end

    # The form is read as it is sent, and SoundCloud is told its length up front.
    def form_request(verb, path, form)
      api_request(verb, path).tap do |request|
        request.content_type = form.content_type
        request.content_length = form.size
        request.body_stream = form
      end
    end

    # What SoundCloud answered with, parsed.
    def answer_to(request, **)
      JSON.parse(accepted(request, **).body)
    end

    # SoundCloud's response once it has said yes. Anything else is raised.
    def accepted(request, unauthorized: [ 401 ])
      response = deliver(request)
      status = response.code.to_i

      if unauthorized.include?(status)
        raise Soundcloud::Unauthorized
      elsif !response.is_a?(Net::HTTPSuccess)
        raise Soundcloud::Refused.new(status, message_in(response) || "SoundCloud answered with status #{status}.")
      end

      response
    end

    def deliver(request)
      http = connection_to(request.uri)
      http.request(request)
    rescue *DROPPED
      raise Soundcloud::Unreachable.new(cut_off: true)
    ensure
      http.finish if http&.started?
    end

    # Opened before anything is sent, so a caller can tell not reaching SoundCloud from losing it
    # halfway. Net::HTTP would send a cut-off PUT a second time by itself; nothing here is sent twice.
    def connection_to(uri)
      Net::HTTP.new(uri.host, uri.port).tap do |http|
        http.use_ssl = uri.scheme == "https"
        http.open_timeout, http.write_timeout, http.read_timeout = OPEN_TIMEOUT, WRITE_TIMEOUT, READ_TIMEOUT
        http.max_retries = 0
        http.start
      end
    rescue *DROPPED
      raise Soundcloud::Unreachable.new(cut_off: false)
    end

    # The sentence in SoundCloud's error, when it sent one. Never the body it came in.
    def message_in(response)
      error = JSON.parse(response.body.to_s)
      redact(error["message"]).squish.truncate(MESSAGE_LIMIT).presence if error.is_a?(Hash)
    rescue JSON::ParserError
      nil
    end

    # SoundCloud has no reason to repeat a secret it was sent. What reaches the owner never does.
    def redact(text)
      [ @access_token, Soundcloud.client_secret ].compact_blank
        .reduce(text.to_s) { |redacted, secret| redacted.gsub(secret, "[secret]") }
    end
end
