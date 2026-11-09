class User < ApplicationRecord
  # Normalized the way an address is on its way into the database, since a deploy's
  # environment carries what was written there, trailing newline and capitals and all.
  OWNER_EMAIL = ENV.fetch("OWNER_EMAIL", "kieran@example.com").strip.downcase

  # A line break, a tab and the rest of the control characters, and the characters that turn
  # the direction text is read in: a name is shown inside other people's pages.
  NOT_PLAIN = /[\p{Cc}\p{Zl}\p{Zp}\u061C\u200E\u200F\u202A-\u202E\u2066-\u2069]/

  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :samples, dependent: :destroy
  has_many :arrangements, dependent: :destroy
  has_many :takes, dependent: :destroy
  has_many :sound_files, dependent: :destroy
  has_one :soundcloud_connection, dependent: :destroy
  has_one :agent_key, class_name: "Agent::Key", dependent: :destroy
  has_many :soundcloud_uploads, dependent: :destroy
  # Each piece removes its own audio and covers as it goes.
  has_many :published_pieces, dependent: :destroy
  # Each export removes its own audio as it goes.
  has_many :exports, dependent: :destroy
  # The invitation the account was made by stays, as the owner's record of it.
  has_one :account_invitation, dependent: :nullify

  # Squished of its spaces alone. What else `squish` takes out, a line break or a tab, is no
  # part of a line and is left in to be refused.
  ONE_LINE = ->(text) { text.gsub(/\p{Zs}+/, " ").delete_prefix(" ").delete_suffix(" ") }

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :name, with: ONE_LINE

  # A name is what other people are shown of an account, never its address. An account from
  # before there were names has none until its person gives one; one made by an invitation
  # is asked for it there.
  validate :name_is_one_plain_line, if: -> { name || validation_context == :acceptance }
  # A password chosen on the page, which is where an invitation is accepted. The owner's comes
  # from the server's environment and a lost one from its console, and neither is measured.
  validate :password_is_the_right_length, on: :acceptance

  # A new password signs every browser and device out. A token is good for as
  # long as its session is, so this is what ends the one on a lost laptop.
  after_update -> { sessions.destroy_all }, if: :saved_change_to_password_digest?

  # A share is against an address, and stays with the account that opened it. An account that
  # goes takes both kinds with it, and its mark from the pieces it saved last. That is no save
  # of those pieces: it is written past their callbacks, and in SQL of its own, since a
  # column and its value would have the pieces' revisions counted up. An account that changes
  # its address leaves the shares nobody opened to nobody, so that they are not there for
  # whoever has the address next.
  before_destroy -> { PieceShare.live.of(self).each(&:end!) }
  before_destroy -> { Arrangement.where(saved_by_id: id).update_all("saved_by_id = NULL") }
  after_update -> { PieceShare.live.where(member_id: nil, email_address: email_address_before_last_save).each(&:end!) },
    if: :saved_change_to_email_address?

  # The single account this app belongs to. Seeding and dev auto-login share it so a
  # fresh checkout works without a manual `db:seed`.
  def self.owner
    find_or_create_by!(email_address: OWNER_EMAIL) { |user| user.password = owner_password }
  rescue ActiveRecord::RecordNotUnique
    find_by!(email_address: OWNER_EMAIL)
  end

  # The account of someone who signs in with Every: the one made at their first sign-in, or a
  # new one with the address and name Every gives. Every makes an account for an address with
  # nothing mailed to it first, so its word does not prove an address: an address that is
  # already another account's, or the owner's, is never signed in to this way, and nil is
  # the answer. The password of an account made here is one nobody is told.
  def self.for_every(member)
    find_by(every_user_id: member.id) || made_for_every(member)
  rescue ActiveRecord::RecordNotUnique
    # The same member's second return, at the same moment: the first made the account.
    find_by(every_user_id: member.id)
  end

  # A name Every gives that is no name here is left out, and the person gives one later.
  def self.made_for_every(member)
    return if member.email_address == OWNER_EMAIL || exists?(email_address: member.email_address)

    new(email_address: member.email_address, every_user_id: member.id, password: SecureRandom.base58(32),
      name: member.name.to_s.first(40).presence).tap do |user|
      user.name = nil if user.invalid? && user.errors[:name].any?
      user.save!
    end
  end

  def self.owner_password
    ENV["OWNER_PASSWORD"].presence || default_owner_password
  end

  # Written here for all to read, so production never falls back to it: on a public
  # address it would let in anyone who has seen this file.
  def self.default_owner_password
    raise "OWNER_PASSWORD is not set. Production has no default owner password." if Rails.env.production?

    "ambient-live"
  end

  private_class_method :owner_password, :default_owner_password, :made_for_every

  # Whether this is the account the app belongs to. What is there for everyone, such as the
  # desktop app to download, is the owner's alone to change.
  def owner?
    email_address == OWNER_EMAIL
  end

  # Whether the account's address is known to be its person's: an invitation's is, since its
  # link went to whoever the owner sent it to, and the owner's is. One that came by Every is
  # only Every's word (User.for_every), so a piece shared with that address does not open to it.
  def address_proven?
    every_user_id.nil?
  end

  # What the page shows of who is signed in, and whether they make invitations.
  def account
    { email: email_address, name: name, id: public_id, invites: owner? }
  end

  # What an account is told apart by where its address must not go: in what another account's
  # page is sent, and in what a page keeps of whose piece it holds. It is made from the row's
  # id under a key of the server's own, so it stays the same and gives neither away.
  def public_id
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.key_generator.generate_key("account id"), "account #{id}").first(16)
  end

  private
    # One sentence in place of Rails's own words for a password that is missing or too long.
    def password_is_the_right_length
      unless password.to_s.length >= 10 && password.to_s.bytesize <= 72
        errors.delete :password
        errors.add :password, "A password is 10 characters or more, and 72 bytes at most."
      end
    end

    def name_is_one_plain_line
      if !name.to_s.length.between?(1, 40)
        errors.add :name, "A name is 1 to 40 characters."
      elsif name.include?("@")
        errors.add :name, "A name has no @ in it."
      elsif name.match?(NOT_PLAIN)
        errors.add :name, "A name is one line of plain text."
      end
    end
end
