class User < ApplicationRecord
  # Normalized the way an address is on its way into the database, since a deploy's
  # environment carries what was written there, trailing newline and capitals and all.
  OWNER_EMAIL = ENV.fetch("OWNER_EMAIL", "kieran@example.com").strip.downcase

  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :samples, dependent: :destroy
  has_many :arrangements, dependent: :destroy
  has_many :takes, dependent: :destroy
  has_many :sound_files, dependent: :destroy
  has_one :soundcloud_connection, dependent: :destroy
  has_one :agent_key, class_name: "Agent::Key", dependent: :destroy
  has_many :soundcloud_uploads, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  # A new password signs every browser and device out. A token is good for as
  # long as its session is, so this is what ends the one on a lost laptop.
  after_update -> { sessions.destroy_all }, if: :saved_change_to_password_digest?

  # The single account this app belongs to. Seeding and dev auto-login share it so a
  # fresh checkout works without a manual `db:seed`.
  def self.owner
    find_or_create_by!(email_address: OWNER_EMAIL) { |user| user.password = owner_password }
  rescue ActiveRecord::RecordNotUnique
    find_by!(email_address: OWNER_EMAIL)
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

  private_class_method :owner_password, :default_owner_password

  # Whether this is the account the app belongs to. What is there for everyone, such as the
  # desktop app to download, is the owner's alone to change.
  def owner?
    email_address == OWNER_EMAIL
  end

  # What the page shows of who is signed in.
  def account
    { email: email_address }
  end
end
