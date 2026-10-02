# The owner's sign-in at SoundCloud: the token pair uploads are made with, whose account it is,
# and whether SoundCloud still accepts it. An account has one at most. The tokens never leave
# the server.
class SoundcloudConnection < ApplicationRecord
  # A token this close to its end is replaced, so that a call made with it has time to arrive.
  EXPIRY_MARGIN = 1.minute

  belongs_to :user

  encrypts :access_token, :refresh_token

  # Trades the code SoundCloud sent the owner back with for a sign-in, and keeps it in place of
  # any the account had. The address is the one the consent was asked from.
  #
  # The row is replaced, never updated: an update reads the old tokens to compare them, and ones
  # encrypted under a secret the server no longer has cannot be read. SoundCloud is asked before
  # the transaction opens, since SQLite lets nothing else write while one is.
  def self.establish(user:, code:, verifier:, redirect_uri:)
    tokens = Soundcloud::Client.new.exchange(code: code, verifier: verifier, redirect_uri: redirect_uri)
    account = account_behind(tokens)

    transaction do
      where(user_id: user.id).delete_all
      create!(user: user, **tokens.to_h, **account, redirect_uri: redirect_uri, needs_reconnect: false)
    end
  end

  # Whose tokens these are. They are worth keeping when SoundCloud will not say, or says
  # it in a way that cannot be read.
  def self.account_behind(tokens)
    Soundcloud::Client.new(access_token: tokens.access_token).me.to_h
  rescue Soundcloud::Error, JSON::ParserError
    { urn: nil, username: nil, permalink_url: nil }
  end

  private_class_method :account_behind

  # What the page shows of the connection.
  def summary
    { username: username, permalink_url: permalink_url, needs_reconnect: needs_reconnect }
  end

  # An access token SoundCloud will take, refreshed first when the stored one has run out.
  # Raises Soundcloud::Unauthorized when only connecting again will get one.
  def fresh_access_token
    raise Soundcloud::Unauthorized if needs_reconnect?

    expired? ? refreshed_access_token : access_token
  rescue ActiveRecord::Encryption::Errors::Decryption
    # Encrypted under a secret the server no longer has.
    require_reconnect
    raise Soundcloud::Unauthorized
  end

  # SoundCloud has stopped accepting the sign-in. The row stays, so the page can say whose it was.
  def require_reconnect
    update!(needs_reconnect: true)
  end

  private
    def expired?
      expires_at <= EXPIRY_MARGIN.from_now
    end

    # No transaction is open while SoundCloud is asked: SQLite lets nothing else write for as
    # long as one is. The pair is then written only over the one it was made from.
    def refreshed_access_token
      spent = refresh_token
      tokens = Soundcloud::Client.new.refresh(refresh_token: spent, redirect_uri: redirect_uri)

      with_lock { update!(tokens.to_h) if refresh_token == spent }
      access_token
    rescue Soundcloud::Unauthorized
      # A refresh token works once. Another refresh may have spent it first, and stored what it got.
      with_lock { require_reconnect if refresh_token == spent }
      raise if needs_reconnect?

      access_token
    end
end
