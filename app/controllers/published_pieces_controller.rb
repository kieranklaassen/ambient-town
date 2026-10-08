# What an account has published to the public place, as its Upload panel asks with `fetch`:
# the list with the limits, a piece announced with a small form, its file put after it in
# slices, each at its byte offset, and a piece taken down. The file is the piece's audio or,
# for a playable piece, the piece itself, and both are put at the one address, which was
# named when audio was all there was. What anyone sees of a published piece is
# PublicPiecesController's, and its pages ask here which of the pieces are the visitor's own
# (`mine`), so that an account deletes a piece where it is listened to as well.
class PublishedPiecesController < ApplicationController
  include AccountEndpoint

  SIGNED_OUT = "Sign in to publish a piece."
  TOO_MANY = "Too many publishes. Wait a moment and try again."
  COVER_NOT_STORED = "The server could not store the piece's cover, so the piece is not in your account. Try again."
  NO_LENGTH = "A slice is sent with its length, and is #{PublishedPiece::SLICE_LIMIT / 1.megabyte} MB at most."
  TOO_MUCH = "That is more than this piece was announced with. Publish it again."
  NOT_AN_MP3 = "The audio that arrived is not an MP3, so the server did not keep it. Publish the piece again."
  NOT_A_PIECE = "What arrived is not a piece as Ambient Town saves one, so the server did not keep it. Publish the piece again."
  GAVE_WAY = "This publish is no longer on the server: another one took its place, or it went too long without the rest of it. " \
    "Press Publish to send the piece again."
  NOT_THERE = "That piece is not among your published pieces. It may have been taken down already."

  wrap_parameters false
  # The public place is open to anyone, and each of its pages asks whose pieces it shows.
  allow_without_early_access only: :mine
  allow_unauthenticated_access only: :mine
  rate_limit to: 30, within: 1.minute, only: :create, with: -> { render_error TOO_MANY, :too_many_requests }
  before_action :set_piece, only: %i[ audio destroy ]

  # A piece that went while its slice was being written is answered as one that had gone before.
  rescue_from(ActiveRecord::RecordNotFound) { piece_gone }

  def index
    render json: list
  end

  # Which published pieces are the visitor's own: each by the slug its address ends in, which
  # is how a public page knows a piece, and by the uid it is taken down with. A page of the
  # public place asks once it is drawn, whoever is looking, since the page itself is the same
  # for everyone and is kept (PublicPiecesController). A visitor who is not signed in, or
  # whose account has nothing there, is answered with no pieces and is sent no cookie. An
  # account with pieces is handed the token a take-down is sent with as well: the public
  # pages are written without one. Neither answer is to be kept by anything between here and
  # the page, or by the browser: it is the visitor's own, and one of the two holds a token.
  def mine
    own = authenticated? ? pieces.published.newest_first.pluck(:slug, :uid) : []

    no_store
    render json: { pieces: own.map { |slug, uid| { slug: slug, uid: uid } }, token: (form_authenticity_token if own.any?) }.compact
  end

  # Announcing the same uid twice makes one piece: the answer says how much of it the server
  # holds. An announcement that names no kind is an audio piece's, as a page from before
  # there were two sends it, and one that names a kind the server does not know is refused
  # with the rest of what can be wrong in it. A refusal for want of room has the numbers
  # beside its sentence, since the panel shows them and they are what the sentence turns on.
  def create
    piece = PublishedPiece.announce(Current.user, announcement)

    if piece.persisted?
      render json: summary(piece), status: piece.previously_new_record? ? :created : :ok
    elsif piece.disk_full?
      render_error refusal(piece), :insufficient_storage
    elsif piece.no_room?
      render json: { error: refusal(piece), **PublishedPiece.room_for(Current.user) }, status: :unprocessable_entity
    else
      render_error refusal(piece), :unprocessable_entity
    end
  rescue SystemCallError, ActiveStorage::IntegrityError
    cover_not_stored
  end

  # A slice of the piece's file, as raw bytes. One the server already holds is answered as if
  # it had just been written, since the page sends a slice again when it did not hear the
  # answer. A slice of no bytes would read as one that is held, so its length is asked for
  # first. A first slice that does not begin as a file of the piece's kind does takes the
  # piece away, and is told which kind it was not. The last slice publishes the piece, and
  # its answer says so.
  def audio
    offset, length = params[:offset].to_i, request.content_length.to_i
    return render_error NO_LENGTH, :unprocessable_entity unless length.between?(1, PublishedPiece::SLICE_LIMIT)

    taken = @piece.receive(request.body, offset: offset, length: length)

    if @piece.destroyed?
      render_error @piece.playable? ? NOT_A_PIECE : NOT_AN_MP3, :unprocessable_entity
    elsif taken || @piece.holds?(offset + length)
      render json: summary(@piece)
    elsif offset + length > @piece.byte_size
      render_error TOO_MUCH, :unprocessable_entity
    else
      render json: { error: "The server has #{@piece.bytes_received} bytes of this piece. Carry on from there.",
                     bytes_received: @piece.bytes_received }, status: :conflict
    end
  rescue SystemCallError
    not_stored @piece
  end

  # Takes a piece down: its row, its file and its covers go, and its address answers 404
  # from then on. The answer is the list as it now stands.
  def destroy
    @piece.destroy
    render json: list
  end

  private
    def pieces
      Current.user.published_pieces
    end

    # By its uid among the account's own pieces, so nobody reaches another account's.
    def set_piece
      @piece = pieces.find_by!(uid: params[:uid])
    end

    # A fetch from the panel has no use for the login page, and is told in the panel's own words.
    def request_authentication
      render_error SIGNED_OUT, :unauthorized
    end

    # A slice finds its piece gone in two ways, both the server's doing, and is told what to
    # press. A piece to take down that is not there may have been taken down from another tab.
    def piece_gone
      render_error action_name == "audio" ? GAVE_WAY : NOT_THERE, :not_found
    end

    # What the panel shows of the account: its published pieces, newest first, what it may
    # hold and what it holds, where the public list is, and the name listeners see. An
    # account with no name cannot publish until it has one.
    def list
      { pieces: pieces.published.newest_first.map { |piece| summary(piece) }, **PublishedPiece.room_for(Current.user),
        place: public_pieces_url, name: Current.user.name.presence }
    end

    # The address is the whole of it, so that the panel's Open and Copy and an agent's answer
    # are the same string.
    def summary(piece)
      piece.summary.merge(address: public_piece_url(piece.slug))
    end

    def announcement
      params.permit(:uid, :kind, :title, :description, :byte_size, :duration, tags: [], wave: []).merge(covers)
    end

    # A cover is a file the form carries. Anything else under its name is no cover.
    def covers
      params.permit(:cover, :cover_small).select { |_name, cover| cover.respond_to?(:tempfile) }
    end

    def refusal(piece)
      piece.errors.full_messages.to_sentence
    end

    # A piece's row is written before its covers' bytes are. Where the disk would not take
    # them the row goes again: left there, the same uid announced again would be answered
    # with it, and the piece would be published with a cover nobody can fetch.
    def cover_not_stored
      pieces.receiving.find_by(uid: params[:uid].to_s)&.destroy
      render_error COVER_NOT_STORED, :insufficient_storage
    end
end
