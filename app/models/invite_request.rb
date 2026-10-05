# An address someone left on the landing page, asking to be let in. It is a note to the
# owner and nothing more: no mail goes to it, and it opens nothing by itself.
class InviteRequest < ApplicationRecord
  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, length: { maximum: 254 }, format: { with: URI::MailTo::EMAIL_REGEXP }

  scope :oldest_first, -> { order(:created_at, :id) }

  # Asking twice is asking once. The address is unique in the table and not in a
  # validation, so the second request finds the first and is thanked the same: the page
  # never says whether an address was already there.
  def self.ask(email_address)
    create_or_find_by(email_address: email_address)
  end

  # A line of the owner's list.
  def to_s
    "#{created_at.to_date.iso8601} #{email_address}"
  end
end
