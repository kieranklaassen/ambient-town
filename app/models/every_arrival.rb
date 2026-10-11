# Someone the Every door let in: the address, when it first came, and whether the site made
# the Every account (made) or the person came with one (member). It is a note to the owner,
# like the invite list: no mail goes to it, and nothing reads it but the owner's list and
# the day's ceiling on accounts made.
class EveryArrival < ApplicationRecord
  KINDS = %w[ made member ].freeze

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, length: { maximum: 254 }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :kind, inclusion: { in: KINDS }

  scope :oldest_first, -> { order(:created_at, :id) }
  scope :made, -> { where(kind: "made") }
  scope :members, -> { where(kind: "member") }

  class << self
    # An address is on the list once, as it first came. One the site made an account for
    # stays made, with its first day, when the person later signs in as a member. So the
    # entry is found by the address alone, and the kind is given only to a new one.
    def note(email_address, kind)
      create_or_find_by(email_address: email_address) { |arrival| arrival.kind = kind }
    end

    # The address in what was typed, as the list would keep it, or nil when it is not one.
    def address_in(text)
      arrival = new(email_address: text)
      arrival.validate
      arrival.email_address unless arrival.errors.include?(:email_address)
    end

    # How many Every accounts the site made in the last day, which the ceiling reads.
    def made_in_the_last_day
      made.where(created_at: 24.hours.ago..).count
    end

    # What the owner's list opens with.
    def summary
      "made #{made.count}, member #{members.count}, made in the last 24 hours #{made_in_the_last_day}"
    end
  end

  # A line of the owner's list.
  def to_s
    "#{created_at.to_date.iso8601} #{kind} #{email_address}"
  end
end
