# An invitation to make an account, for one email address. The site's owner makes it and sends
# its address on by their own means: no mail goes out from here. That address ends in a token,
# and what is kept is the token's digest, so nothing in the table opens an account. It is good
# once and for a week, and it only ever makes an account: none that exists is changed by it.
class AccountInvitation < ApplicationRecord
  LIFETIME = 1.week
  NO_ADDRESS = "That does not look like an email address."

  belongs_to :user, optional: true

  # In memory alone, on the invitation that was just made. It cannot be read again.
  attr_reader :token

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, format: { with: URI::MailTo::EMAIL_REGEXP, message: NO_ADDRESS }
  before_create :issue_token

  scope :unaccepted, -> { where(accepted_at: nil) }
  scope :waiting, -> { unaccepted.where("expires_at > ?", Time.current) }
  scope :expired, -> { unaccepted.where(expires_at: ..Time.current) }
  scope :newest_first, -> { order(created_at: :desc, id: :desc) }

  # Makes the invitation for an address, in place of one that waited for it, and answers it
  # with its token. An address that has an account gets none, and neither does what is no
  # address: the answer is then not kept, and says why in its errors.
  def self.make(email_address)
    new(email_address: email_address, expires_at: LIFETIME.from_now).tap do |invitation|
      next unless invitation.valid?

      if User.exists?(email_address: invitation.email_address)
        invitation.errors.add :email_address, "That address has an account already, so it gets no invitation."
      else
        transaction do
          unaccepted.where(email_address: invitation.email_address).or(expired).delete_all
          invitation.save!
        end
      end
    end
  end

  # The invitation a token opens, or nil: for a token that was never made, and for one whose
  # invitation was accepted, cancelled or replaced, or has run out.
  def self.live(token)
    waiting.find_by(token_digest: Digest::SHA256.hexdigest(token.to_s))
  end

  # Makes the account. The answer is the account; or one that was not made, with why in its
  # errors, where the name or the password was refused, and the invitation is then still to be
  # accepted; or nil where the invitation is no longer live, or its address has an account.
  #
  # The password is hashed before the transaction opens: that is slow on purpose, and the
  # database takes one writer at a time. Inside it the row is claimed first, by an update only
  # one of two acceptances can make, and the address is looked for again.
  def accept(name:, password:)
    user = User.new(email_address: email_address, name: name, password: text(password))
    return user unless user.valid?(:acceptance)

    transaction do
      raise ActiveRecord::Rollback unless claim && !User.exists?(email_address: email_address)

      user.save!(context: :acceptance)
      update_columns(user_id: user.id)
    end

    return unless user.persisted?

    reload
    user
  end

  def state
    if accepted_at
      "accepted"
    elsif expires_at > Time.current
      "waiting"
    else
      "expired"
    end
  end

  # What the site's owner is shown of an invitation. Its token is not in it: the address that
  # carries the token is shown once, when the invitation is made.
  def summary
    { id: id, email_address: email_address, state: state, expires_at: expires_at }.tap do |shown|
      shown[:name] = user&.name if accepted_at
    end
  end

  private
    def issue_token
      @token = SecureRandom.urlsafe_base64(32)
      self.token_digest = Digest::SHA256.hexdigest(@token)
    end

    def claim
      self.class.waiting.where(id: id).update_all(accepted_at: Time.current) == 1
    end

    # Anything but text is no password, and neither is text with a NUL in it, which bcrypt
    # does not take.
    def text(given)
      given.is_a?(String) && given.exclude?("\0") ? given : ""
    end
end
