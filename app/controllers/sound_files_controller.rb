# The audio files saved sessions use, as they are. The page uploads one the
# account lacks before it saves a session that names it, and fetches one when
# it opens such a session where the sound itself is not at hand.
class SoundFilesController < ApplicationController
  include AccountEndpoint

  # A file that is gone from the disk is as far out of reach as one the account never had.
  rescue_from(ActiveRecord::RecordNotFound, ActionController::MissingFile) { render_error "That sound's file is not in your account.", :not_found }

  def index
    render json: { sound_files: Current.user.sound_files.pluck(:uid) }
  end

  # As bytes to save, never as something a browser would play or show in place:
  # what kind of file it is, is the page's to know, from the session.
  def show
    file = Current.user.sound_files.find_by!(uid: params[:uid])
    send_audio file.audio, type: "application/octet-stream", filename: file.uid
  end

  # Uploading a file the account already has changes nothing: the uid is a
  # hash of its bytes.
  def create
    file = Current.user.sound_files.find_or_initialize_by(uid: params[:uid].to_s)
    return render json: { uid: file.uid } if file.persisted?

    file.audio.attach(params[:audio]) if params[:audio].respond_to?(:tempfile)
    if file.save
      render json: { uid: file.uid }, status: :created
    elsif file.errors.of_kind?(:uid, :taken)
      # Sent twice at once: the other upload went in after this one looked for the file.
      render json: { uid: file.uid }
    else
      render_error file.errors.full_messages.to_sentence, :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    render json: { uid: file.uid }
  rescue SystemCallError, ActiveStorage::IntegrityError
    not_stored file
  end
end
