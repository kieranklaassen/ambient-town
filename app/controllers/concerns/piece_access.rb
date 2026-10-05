# Who may do what with a piece. A piece is its owner's, and theirs alone to rename, delete
# and share; a person it is shared with opens and saves it (PieceShare). Every controller
# that acts on one piece finds it here and nowhere else, so that none of them decides for
# itself whose pieces an account can reach.
#
# The piece is the one the path names. Its owner and the people it is shared with get it.
# Someone it was shared with before is told that the share ended, whether or not the piece
# is still there: answered as a piece that is gone, their page would save what it holds
# afresh, as a piece of their own, without being asked. Anyone else is told there is no
# such piece, with the account that was asked, since a page may hold a piece that it opened
# under another account.
module PieceAccess
  extend ActiveSupport::Concern

  GONE = "That saved session is gone."
  SHARE_ENDED = "This piece is no longer shared with you."
  OWNERS_ALONE = "Only the person whose piece this is can do that."
  NAMELESS = "Sharing shows other people your name, and your account has none yet. Give it one under Your name in Settings."

  included do
    before_action :set_piece, if: :piece_id

    # A piece that went while it was being saved or shared is answered as one that had gone before.
    rescue_from(ActiveRecord::RecordNotFound) { refuse_piece }
  end

  private
    # Read from the path alone: a body or a query can name any piece it likes.
    def piece_id
      request.path_parameters[:arrangement_id] || request.path_parameters[:id]
    end

    def set_piece
      @arrangement = Arrangement.find_by(id: piece_id)
      return if @arrangement&.user_id == Current.user.id

      @share = @arrangement&.share_of(Current.user)
      refuse_piece unless @share
    end

    # Any share of this account's that names the piece says it was once shared with them,
    # and no longer: one that ended, and one whose piece is gone or is another by now.
    def refuse_piece
      PieceShare.of(Current.user).exists?(arrangement_id: piece_id) ? share_ended : piece_gone
    end

    # Whether the one who asks is a person the piece is shared with, and not its owner.
    def member?
      @share.present?
    end

    def require_owner
      render_error OWNERS_ALONE, :forbidden if member?
    end

    # For what only a person the piece is shared with can ask. Its owner has no share of it.
    def require_member
      piece_gone unless member?
    end

    # A name is what the people who share a piece are shown of each other.
    def require_name
      render_error NAMELESS, :unprocessable_entity if Current.user.name.blank?
    end

    # The owner is shown a person's name once that person has opened the piece, and by then
    # knows that the address has an account. A link on another site can send a signed-in
    # browser to a piece, cookie and all, so that alone opens nothing: only the page's own
    # request does, which carries its forgery token in a header, or a device's, with its token.
    def mark_opened
      @share.open_by(Current.user) if member? && (valid_authenticity_token?(session, request.x_csrf_token) || find_session_by_token.present?)
    end

    def piece_gone
      render json: { error: GONE, account: Current.user.public_id }, status: :not_found
    end

    # The field beside the sentence is what the page goes by: a refusal without it is any other.
    def share_ended
      render json: { error: SHARE_ENDED, share: "ended" }, status: :forbidden
    end
end
