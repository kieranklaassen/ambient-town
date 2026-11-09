# A piece shared with an email address. Whichever account has that address may open the piece
# and save it, as its owner does; the first account to open it is the one the share stays
# with, whatever becomes of the address after.
#
# The piece, its owner and that account are kept as plain numbers. The row of a share that
# stays with an account is kept when the share ends and when the piece goes, so that the
# person it was shared with can still be told the share ended: their page may hold the piece.
# A row gives access only while it stands: it has not ended, the piece it names is still
# its owner's, and the piece is no younger piece that was given the same id.
class PieceShare < ApplicationRecord
  LIMIT = 20

  NO_ADDRESS = "That does not look like an email address."
  OWN_ADDRESS = "That is your own address. A piece is shared with someone else."
  FULL = "A piece is shared with #{LIMIT} addresses at most. End a share to make room for another."

  belongs_to :arrangement, optional: true
  belongs_to :member, class_name: "User", optional: true

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, format: { with: URI::MailTo::EMAIL_REGEXP, message: NO_ADDRESS }

  scope :live, -> { where(ended_at: nil) }
  scope :standing, -> {
    live.joins(:arrangement).where("piece_shares.owner_id = arrangements.user_id AND piece_shares.shared_at >= arrangements.created_at")
  }
  # An account's own: the ones it opened, and the ones nobody opened that are for its address,
  # where the address is known to be its person's (User#address_proven?).
  scope :of, ->(user) {
    user.address_proven? ? where(member_id: user.id).or(where(member_id: nil, email_address: user.email_address)) : where(member_id: user.id)
  }

  # Shares the piece with an address and answers the share; or one that was not made, with why
  # in its errors, for what is no address, for the owner's own, and for one address too many.
  # An address the piece is shared with already keeps its share as it is. A share that ended
  # is taken up again in its own row, as one not opened yet: the person is told of the piece
  # again, and the owner is shown their name once they open it again. It stays with the
  # account that opened it before while that account has the address, and with nobody otherwise.
  #
  # The piece is read again and its shares are counted inside the transaction that writes,
  # which the database gives to one writer at a time: so neither a delete of the piece nor
  # another share comes between the look and the row.
  def self.share(piece, email_address)
    share = new(arrangement_id: piece.id, email_address: email_address)
    return share unless share.valid?

    transaction do
      piece = Arrangement.select(:id, :user_id, :created_at).find(share.arrangement_id)
      standing = piece.shares.find_by(email_address: share.email_address)

      if standing
        standing
      elsif share.email_address == piece.user.email_address
        share.tap { share.errors.add :email_address, OWN_ADDRESS }
      elsif piece.shares.count >= LIMIT
        share.tap { share.errors.add :email_address, FULL }
      else
        piece.piece_shares.find_or_initialize_by(email_address: share.email_address).tap do |row|
          row.member = nil unless row.member&.email_address == row.email_address
          row.update!(owner_id: piece.user_id, shared_at: Time.current, ended_at: nil, opened_at: nil)
        end
      end
    end
  rescue ActiveRecord::RecordNotUnique
    # Where the look and the row were parted after all, the table's index refused this one: the other share is the share.
    find_by!(arrangement_id: share.arrangement_id, email_address: share.email_address)
  end

  # The account that opens the share first is the one it stays with: a share that is open is
  # left as it is. One that was taken up again is opened again, by the account it stayed with.
  def open_by(user)
    update!(opened_at: Time.current, member: user) unless opened_at
  end

  # A share no account ever opened goes altogether, so that an address typed wrong is not kept.
  # One that stays with an account is kept as ended, opened or not since it was last made:
  # the row is what tells that account the share ended.
  def end!
    opened_at || member_id ? update!(ended_at: Time.current) : destroy!
  end

  # What the piece's owner is shown of a share: a hint of the address they typed, and the
  # person's name once that person has opened the piece. Nobody else is shown any of it.
  def summary
    { id: id, hint: hint, since: shared_at.iso8601, opened: opened_at.present? }.tap do |shown|
      shown[:name] = member&.name if opened_at
    end
  end

  private
    def hint
      email_address.sub(/\A(.)[^@]*/, '\1…')
    end
end
