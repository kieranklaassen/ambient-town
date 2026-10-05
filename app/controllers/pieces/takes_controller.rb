# The audio of the recorded takes a piece uses, asked for through the piece by whoever may
# open it. The takes are its owner's, in the owner's account, wherever they were uploaded
# from: a person the piece is shared with lists and fetches the ones the saved piece names,
# and uploads one before a save of theirs that names it. The owner's own page asks
# TakesController, as it always did.
class Pieces::TakesController < ApplicationController
  include AccountEndpoint
  include PieceAccess

  rescue_from(ActiveRecord::RecordNotFound) { render_error "The audio of that take is not with this piece.", :not_found }

  def index
    render json: { takes: named.pluck(:uid) }
  end

  def show
    take = named.find_by!(uid: params[:uid])
    send_audio take.audio, type: "audio/wav", filename: "#{take.uid}.wav"
  end

  # Uploading a take the owner already has changes nothing: a take never changes once it is
  # recorded. The answer is the same either way, so that it does not say which takes the
  # owner has.
  def create
    take = @arrangement.user.takes.find_or_initialize_by(uid: params[:uid].to_s)
    return render json: { uid: take.uid } if take.persisted?

    take.audio.attach(params[:audio]) if params[:audio].respond_to?(:tempfile)
    if take.save || take.errors.of_kind?(:uid, :taken)
      # Taken when it was sent twice at once: the other upload went in after this one looked for the take.
      render json: { uid: take.uid }
    else
      render_error take.errors.full_messages.to_sentence, :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    render json: { uid: take.uid }
  rescue SystemCallError, ActiveStorage::IntegrityError
    not_stored take
  end

  private
    # The owner's takes that the saved piece names: no other audio of theirs is reached through it.
    def named
      @arrangement.user.takes.where(uid: @arrangement.take_uids)
    end
end
