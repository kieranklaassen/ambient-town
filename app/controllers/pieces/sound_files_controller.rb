# The audio files a piece uses, asked for through the piece by whoever may open it. The
# files are its owner's, in the owner's account, wherever they were uploaded from: a person
# the piece is shared with lists and fetches the ones the saved piece names, and uploads
# one before a save of theirs that names it. The owner's own page asks SoundFilesController,
# as it always did.
class Pieces::SoundFilesController < ApplicationController
  include AccountEndpoint
  include PieceAccess

  NOT_ITS_BYTES = "An audio file sent to a piece that is shared with you goes by the hash of its own bytes."

  rescue_from(ActiveRecord::RecordNotFound) { render_error "That sound's file is not with this piece.", :not_found }

  def index
    render json: { sound_files: named.pluck(:uid) }
  end

  # As bytes to save, never as something a browser would play or show in place:
  # what kind of file it is, is the page's to know, from the piece.
  def show
    file = named.find_by!(uid: params[:uid])
    send_audio file.audio, type: "application/octet-stream", filename: file.uid
  end

  # Uploading a file the owner already has changes nothing: the uid is a hash of its bytes.
  # The answer is the same either way, so that it does not say which files the owner has.
  def create
    return render_error(NOT_ITS_BYTES, :unprocessable_entity) if member? && !named_by_its_bytes?

    file = @arrangement.user.sound_files.find_or_initialize_by(uid: params[:uid].to_s)
    return render json: { uid: file.uid } if file.persisted?

    file.audio.attach(params[:audio]) if params[:audio].respond_to?(:tempfile)
    if file.save || file.errors.of_kind?(:uid, :taken)
      # Taken when it was sent twice at once: the other upload went in after this one looked for the file.
      render json: { uid: file.uid }
    else
      render_error file.errors.full_messages.to_sentence, :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    render json: { uid: file.uid }
  rescue SystemCallError, ActiveStorage::IntegrityError
    not_stored file
  end

  private
    # The owner's files that the saved piece names: no other audio of theirs is reached through it.
    def named
      @arrangement.user.sound_files.where(uid: @arrangement.file_uids)
    end

    # The page takes whatever is under a file's uid for that file's audio, in every piece
    # that carries the file. So from anyone but the owner a file is kept only under the uid
    # its own bytes give it. That leaves out the checksum a page that is handed no hash
    # names a file by, which other bytes can be made to match.
    def named_by_its_bytes?
      params[:audio].respond_to?(:tempfile) && params[:uid] == SoundFile.uid_of(params[:audio].path)
    end
end
