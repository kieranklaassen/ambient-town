require "net/http"

# Speaks to Every over HTTP: the two calls of its products API the door makes, then the
# sign-in's address, its token call and userinfo. However a call goes wrong, it is raised as
# one of Every's errors and written to the log as one line, with the status and never a body.
class Every::Client
  ACCEPT = "application/json"

  # Seconds. A visitor is waiting on the landing page, so Every is given little time, and
  # nothing is sent twice.
  OPEN_TIMEOUT = 2
  ANSWER_TIMEOUT = 4

  # How a connection fails to open, or is lost once it is open.
  DROPPED = [ SystemCallError, SocketError, IOError, Timeout::Error, OpenSSL::SSL::SSLError,
              Net::ProtocolError, Net::HTTPBadResponse ].freeze

  # What Every's sign-in is asked for: the member's address and nothing else.
  SCOPE = "basic_profile"

  # The whole of what Every says when the address already has an account. A sentence that
  # only begins so, or names another field, is a refusal like any other.
  TAKEN = "Email has already been taken"

  # Whether Every holds an account for the address: 200 for any it holds, one a product app
  # made included, and 404 for one it does not. Any other answer is no answer to the question.
  def known?(email_address)
    response = deliver(products_request("/api/v1/users/verify_user", email: email_address), "the lookup")

    case response.code.to_i
    when 200 then true
    when 404 then false
    else raise refused(response, "the lookup")
    end
  end

  # Makes a free Every account for the address, with the door's tags. Answers :made, or :taken
  # when Every turns out to hold the address after all. Every reads the tags under
  # `attribution` and nowhere else. Nothing in its yes is read: it holds a session token for
  # the new account, which the site has no use for. `verify_email` is never sent, since with
  # it Every mails the address a login link.
  def make_account(email_address)
    response = deliver(products_request("/api/v1/users", user: { email: email_address }, attribution: Every::TAGS), "making an account")

    if response.is_a?(Net::HTTPSuccess)
      :made
    elsif response.code.to_i == 500 && error_in(response) == TAKEN
      :taken
    else
      raise refused(response, "making an account")
    end
  end

  # Where a member approves the sign-in. Every is shown a hash of the verifier here, and the
  # verifier itself when the code is exchanged. No campaign tag goes along: Every records
  # tags only at the top of a public page's address.
  def authorize_url(redirect_uri:, state:, verifier:)
    query = { client_id: Every.client_id, redirect_uri: redirect_uri, response_type: "code", scope: SCOPE,
              code_challenge: Base64.urlsafe_encode64(Digest::SHA256.digest(verifier), padding: false),
              code_challenge_method: "S256", state: state }

    "#{Every.site_base}/oauth/authorize?#{query.to_query}"
  end

  # The address of the member behind the code Every sent the browser back with, in lower case.
  # The access token is used for the one call that names the member and is not kept.
  def address_for(code:, verifier:, redirect_uri:)
    access_token = access_token_for(code: code, verifier: verifier, redirect_uri: redirect_uri)
    request = Net::HTTP::Get.new(URI("#{Every.site_base}/oauth/userinfo"), "Authorization" => "Bearer #{access_token}", "Accept" => ACCEPT)

    address = answer_to(request, "userinfo")["email"]
    raise unreadable("userinfo") unless address.is_a?(String) && address.present?

    address.strip.downcase
  end

  private
    def products_request(path, body)
      Net::HTTP::Post.new(URI("#{Every.api_base}#{path}"), "X-API-Key" => Every.api_key.to_s,
        "Content-Type" => "application/json", "Accept" => ACCEPT).tap { |request| request.body = body.to_json }
    end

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
    # show. The line has the call and the status and nothing Every or the visitor sent.
    def told(error)
      Rails.logger.error "Every door: #{error.message}"
      error
    end

    # The sentence in Every's refusal, when it sent one.
    def error_in(response)
      body = JSON.parse(response.body.to_s)
      body["error"] if body.is_a?(Hash)
    rescue JSON::ParserError
      nil
    end
end
