class ArrangementsController < ApplicationController
  include AccountEndpoint
  include PieceAccess

  MAX_BODY_SIZE = 32.megabytes
  CHANGED_ELSEWHERE = "This session was saved from somewhere else since it was opened here."
  NAME_TAKEN = "Name is already the name of a saved session"
  NO_REVISION = "A save of a piece that is shared with you says which save it started from."

  wrap_parameters false
  before_action :reject_oversized_body, only: %i[ create update ]
  before_action :require_owner, only: :destroy
  before_action :require_name, only: %i[ show update ], if: :member?

  # The account's own pieces stay under the key they always had, where a build from before
  # pieces were shared reads them. Other people's are under a key of their own, which it
  # never reads: it would offer to delete them, and save over them by its own rules.
  def index
    render json: { arrangements: own_rows, shared: shared_rows, account: Current.user.public_id }
  end

  def show
    mark_opened
    render json: @arrangement.document
  end

  def create
    save Current.user.arrangements.new(arrangement_params), :created
  end

  # A save that names the revision it started from goes in only over that
  # one: when another device has saved since, it is answered with what is
  # there now, and the person picks. A save that names none goes in as it
  # always did. A revision too large to be a count was never this session's.
  #
  # A save by a person the piece is shared with has to name one: it goes over
  # someone else's work. It leaves the name alone, which is the owner's to give.
  # It marks the share opened, as showing the piece does: whoever saves it has it open.
  def update
    return render_error(NO_REVISION, :unprocessable_entity) if member? && !started_from

    mark_opened
    @arrangement.assign_attributes(member? ? arrangement_params.except("name") : arrangement_params)
    @arrangement.lock_version = started_from if started_from
    save @arrangement, :ok
  rescue ActiveRecord::StaleObjectError, ActiveModel::RangeError
    current = Arrangement.summaries.find(@arrangement.id)
    render json: { error: CHANGED_ELSEWHERE, current: current.summary.merge(saved_by: current.saved_by(Current.user)) }, status: :conflict
  end

  # A delete goes over whatever was saved. One that finds the piece saved since it was read
  # here reads it again inside the transaction it deletes in, where no save comes between.
  def destroy
    @arrangement.destroy!
    head :no_content
  rescue ActiveRecord::StaleObjectError
    Arrangement.transaction { @arrangement.reload.destroy! }
    head :no_content
  end

  private
    # An own row's `revision` is the last save its owner made, and `latest` the piece's: a
    # build from before pieces were shared opens a newer revision by itself, and is to stay
    # on the owner's until its own save is refused and it asks.
    def own_rows
      shared_with = PieceShare.standing.where(owner_id: Current.user.id).group(:arrangement_id).count

      Current.user.arrangements.summaries.latest_first.includes(:saver).map do |piece|
        piece.summary.merge(revision: piece.owners_revision, latest: piece.lock_version,
          shared_with: shared_with.fetch(piece.id, 0), saved_by: piece.saved_by(Current.user))
      end
    end

    def shared_rows
      opened = PieceShare.standing.of(Current.user).where.not(opened_at: nil).pluck(:arrangement_id)

      Arrangement.shared_with(Current.user).summaries.latest_first.includes(:user, :saver).map do |piece|
        piece.summary.merge(by: piece.user.name, saved_by: piece.saved_by(Current.user), opened: opened.include?(piece.id))
      end
    end

    def save(arrangement, status)
      if arrangement.save_by(Current.user)
        render json: arrangement.summary, status: status
      else
        render_error arrangement.errors.full_messages.to_sentence, :unprocessable_entity
      end
    rescue ActiveRecord::RecordNotUnique
      # Another save took the name after this one looked for it: the table's index refused this one.
      render_error NAME_TAKEN, :unprocessable_entity
    end

    # Read as sent: params would drop the nulls from lists inside the score.
    # A save that says nothing of audio files has none: one from an app that
    # does not know of them must not leave another save's behind, to be taken
    # for the files of sounds that happen to have the same numbers. A save is
    # its score: a request without one is refused, where it would have left
    # the session's score in place with the audio files taken from it.
    def arrangement_params
      sent.slice("name", "made", "takes").merge("score" => sent["score"], "files" => sent.fetch("files", []))
    end

    # The revision the device last saw of this session, when it says.
    def started_from
      sent["revision"] if sent["revision"].is_a?(Integer)
    end

    def sent
      @sent ||= JSON.parse(request.raw_post).then { |body| body.is_a?(Hash) ? body : {} }
    rescue JSON::ParserError
      @sent = {}
    end

    def reject_oversized_body
      if request.raw_post.bytesize > MAX_BODY_SIZE
        render_error "This session is too large to save to your account. It is still kept in this browser.", :content_too_large
      end
    end
end
