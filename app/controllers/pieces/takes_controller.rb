# The audio of the recorded takes a piece uses, asked for through the piece by whoever may
# open it. The takes are its owner's, in the owner's account, wherever they were uploaded
# from: a person the piece is shared with lists and fetches the ones the saved piece names,
# and uploads one before a save of theirs that names it. The owner's own page asks
# TakesController, as it always did.
class Pieces::TakesController < ApplicationController
  include AccountEndpoint
  include PieceAccess

  NO_ID_OF_ITS_OWN = "A take sent to a piece that is shared with you goes by an id of its own."

  # A take whose file is gone from the disk is as far out of reach as one the piece never named
  # (as on the owner's own path, TakesController): the page then opens the piece with that take silent.
  rescue_from(ActiveRecord::RecordNotFound, ActionController::MissingFile) { render_error "The audio of that take is not with this piece.", :not_found }

  def index
    render json: { takes: named.pluck(:uid) }
  end

  def show
    take = named.find_by!(uid: params[:uid])
    send_audio take.audio, type: "audio/wav", filename: "#{take.uid}.wav"
  end

  # Uploading a take the owner already has changes nothing: a take never changes once it is
  # recorded. The answer is the same either way, and never that a take was made, so that it
  # does not say which takes the owner has.
  def create
    return render_error(NO_ID_OF_ITS_OWN, :unprocessable_entity) if member? && !named_by_a_uuid?

    keep_audio @arrangement.user.takes.find_or_initialize_by(uid: params[:uid].to_s)
  end

  private
    # The page takes whatever is under an audio file's uid for that file's audio, in every
    # piece that carries the file, and anyone who has the file can tell its uid. What a take
    # was made from cannot be checked, so from anyone but the owner a take is kept only under
    # a UUID, which says nothing of its audio and which nobody can tell beforehand. That is
    # asked of the uid alone, before the owner's takes are looked at, so that the refusal
    # does not say which of them the owner has.
    def named_by_a_uuid?
      Take::UUID.match?(params[:uid].to_s)
    end

    # The owner's takes that the saved piece names: no other audio of theirs is reached through it.
    def named
      @arrangement.user.takes.where(uid: @arrangement.take_uids)
    end
end
