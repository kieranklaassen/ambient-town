# The exports an account keeps, as the Export panel asks with `fetch`, from a page or from
# the desktop app: the list with the limits, a file announced with what the page measured
# of it, its bytes put after it in slices, each at its byte offset, its audio handed back,
# and an export deleted. Whichever machine exported, every machine signed in to the account
# lists the file and can play and save it.
class ExportsController < ApplicationController
  include AccountEndpoint

  SIGNED_OUT = "Sign in to keep exports in your account."
  TOO_MANY = "Too many exports at once. Wait a moment and try again."
  NO_LENGTH = "A slice is sent with its length, and is #{Export::SLICE_LIMIT / 1.megabyte} MB at most."
  TOO_MUCH = "That is more than this file was announced with. Export the piece again."
  NOT_ITS_KIND = "What arrived is not the WAV or MP3 it was announced as, so the server did not keep it."
  GONE = "This export is no longer on the server: it was deleted, or it went too long without the rest of it."
  NOT_THERE = "That export is not in your account. It may have been deleted already."
  NOT_YET = "That export is still arriving."

  wrap_parameters false
  rate_limit to: 60, within: 1.minute, only: :create, with: -> { render_error TOO_MANY, :too_many_requests }
  before_action :set_export, only: %i[ audio download destroy ]

  # An export that went while its slice was being written is answered as one that had gone
  # before, and one whose file is gone as one the account never had.
  rescue_from(ActiveRecord::RecordNotFound, ActionController::MissingFile) { render_error action_name == "audio" ? GONE : NOT_THERE, :not_found }
  # A file that is all here and could not be handed on to where it is kept stays as it is,
  # and is handed on when the page asks again.
  rescue_from(SystemCallError, ActiveStorage::IntegrityError, *ObjectStore::ERRORS) { render_error NOT_STORED, :insufficient_storage }

  def index
    render json: list
  end

  # Announcing the same uid twice makes one export: the answer says how much of it the
  # server holds. A refusal for want of room has the numbers beside its sentence.
  def create
    export = Export.announce(Current.user, announcement)

    if export.persisted?
      render json: summary(export), status: export.previously_new_record? ? :created : :ok
    elsif export.disk_full?
      render_error refusal(export), :insufficient_storage
    elsif export.no_room?
      render json: { error: refusal(export), **Export.room_for(Current.user) }, status: :unprocessable_entity
    else
      render_error refusal(export), :unprocessable_entity
    end
  end

  # A slice of the file, as raw bytes. One the server already holds is answered as if it had
  # just been written, since the page sends a slice again when it did not hear the answer. A
  # slice of no bytes would read as one that is held, so its length is asked for first. The
  # last slice keeps the export, and its answer says so.
  def audio
    offset, length = params[:offset].to_i, request.content_length.to_i
    return render_error NO_LENGTH, :unprocessable_entity unless length.between?(1, Export::SLICE_LIMIT)

    taken = @export.receive(request.body, offset: offset, length: length)

    if @export.destroyed?
      render_error NOT_ITS_KIND, :unprocessable_entity
    elsif taken || @export.holds?(offset + length)
      @export.settle
      render json: summary(@export)
    elsif offset + length > @export.byte_size
      render_error TOO_MUCH, :unprocessable_entity
    else
      render json: { error: "The server has #{@export.bytes_received} bytes of this file. Carry on from there.",
                     bytes_received: @export.bytes_received }, status: :conflict
    end
  end

  # The file as it was exported, under its own name.
  def download
    return render_error NOT_YET, :conflict unless @export.kept?
    raise ActionController::MissingFile, "no audio" unless @export.audio.attached?

    send_audio @export.audio, type: @export.content_type, filename: @export.name
  end

  # The answer is the list as it now stands.
  def destroy
    @export.destroy
    render json: list
  end

  private
    def exports
      Current.user.exports
    end

    # By its uid among the account's own exports, so nobody reaches another account's.
    def set_export
      @export = exports.find_by!(uid: params[:uid])
    end

    def request_authentication
      render_error SIGNED_OUT, :unauthorized
    end

    # What the panel shows of the account: its kept exports, newest first, and what it may
    # hold and what it holds.
    def list
      { exports: exports.kept.newest_first.map { |export| summary(export) }, **Export.room_for(Current.user) }
    end

    def summary(export)
      export.summary.merge(url: audio_export_path(export.uid))
    end

    # Each value as the model takes it: a line of text is text or nothing, a number is a
    # number or nothing.
    def announcement
      said = params.permit(:uid, :name, :content_type, :byte_size, :duration, :lufs, :peak, :piece, :made_on)

      { uid: said[:uid].to_s, name: said[:name].to_s, content_type: said[:content_type].to_s, byte_size: said[:byte_size],
        duration: said[:duration], lufs: said[:lufs].presence, peak: said[:peak].presence,
        piece: said[:piece].presence&.to_s, made_on: said[:made_on].presence&.to_s }
    end

    def refusal(export)
      export.errors.full_messages.to_sentence
    end
end
