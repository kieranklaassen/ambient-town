require "net/http"

# Speaks to Every's sign-in over HTTP: its authorize address, its token call and userinfo.
# However a call goes wrong, it is raised as one of Every's errors and written to the log as
# one line, with the status and never a body.
class Every::Client
  ACCEPT = "application/json"

  # Seconds. Someone is waiting on the return from Every, so Every is given little time, and
  # nothing is sent twice.
  OPEN_TIMEOUT = 2
  ANSWER_TIMEOUT = 4

  # How a connection fails to open, or is lost once it is open.
  DROPPED = [ SystemCallError, SocketError, IOError, Timeout::Error, OpenSSL::SSL::SSLError,
              Net::ProtocolError, Net::HTTPBadResponse ].freeze

  # What Every's sign-in is asked for: who the member is, and nothing else.
  SCOPE = "basic_profile"

  # Where a member approves the sign-in. Every is shown a hash of the verifier here, and the
  # verifier itself when the code is exchanged.
  def authorize_url(redirect_uri:, state:, verifier:)
    query = { client_id: Every.client_id, redirect_uri: redirect_uri, response_type: "code", scope: SCOPE,
              code_challenge: Base64.urlsafe_encode64(Digest::SHA256.digest(verifier), padding: false),
              code_challenge_method: "S256", state: state, **Every::TAGS }

    "#{Every.site_base}/oauth/authorize?#{query.to_query}"
  end

  # The member behind the code Every sent the browser back with. The access token is used for
  # the one call that names the member, and is not kept.
  def member_for(code:, verifier:, redirect_uri:)
    access_token = access_token_for(code: code, verifier: verifier, redirect_uri: redirect_uri)
    request = Net::HTTP::Get.new(URI("#{Every.site_base}/oauth/userinfo"), "Authorization" => "Bearer #{access_token}", "Accept" => ACCEPT)
    info = answer_to(request, "userinfo")

    id, address, name = info.values_at("user_id", "email", "name")
    raise unreadable("userinfo") unless (id.is_a?(Integer) || id.is_a?(String)) && id.to_s.present? && address.is_a?(String) && address.present?

    Every::Member.new(id: id.to_s, email_address: address.strip.downcase, name: (name if name.is_a?(String)))
  end

  private
    # Every's sign-in client is confidential: the token call carries its id and its secret.
    def access_token_for(code:, verifier:, redirect_uri:)
      request = Net::HTTP::Post.new(URI("#{Every.site_base}/oauth/token"), "Accept" => ACCEPT)
      request.form_data = { grant_type: "authorization_code", code: code, code_verifier: verifier, redirect_uri: redirect_uri,
                            client_id: Every.client_id, client_secret: Every.client_secret }

      access_token = answer_to(request, "the token call")["access_token"]
      raise unreadable("the token call") unless access_token.is_a?(String) && access_token.present?

      access_token
    end

    # What Every answered with once it has said yes, parsed.
    def answer_to(request, call)
      response = deliver(request, call)
      raise refused(response, call) unless response.is_a?(Net::HTTPSuccess)

      answer = JSON.parse(response.body.to_s)
      answer.is_a?(Hash) ? answer : raise(unreadable(call))
    rescue JSON::ParserError
      raise unreadable(call)
    end

    # The connection is opened and the request sent once. Net::HTTP would send a request a
    # second time by itself when the connection drops; nothing here is sent twice.
    def deliver(request, call)
      http = Net::HTTP.new(request.uri.host, request.uri.port)
      http.use_ssl = request.uri.scheme == "https"
      http.open_timeout, http.write_timeout, http.read_timeout = OPEN_TIMEOUT, ANSWER_TIMEOUT, ANSWER_TIMEOUT
      http.max_retries = 0
      http.start { http.request(request) }
    rescue *DROPPED
      raise told(Every::Unreachable.new("Every could not be reached for #{call}."))
    end

    def refused(response, call)
      told Every::Refused.new(response.code.to_i, "Every answered #{call} with status #{response.code.to_i}.")
    end

    def unreadable(call)
      told Every::Error.new("Every's answer to #{call} could not be read.")
    end

    # Every error is written down where it is made, so that a caller has only a sentence to
    # show. The line has the call and the status and nothing Every or the person sent.
    def told(error)
      Rails.logger.error "Every: #{error.message}"
      error
    end
end
