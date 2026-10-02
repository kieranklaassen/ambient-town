# The pieces the owner sends to SoundCloud. The page creates an upload with a small form, puts
# the audio after it in slices, each at its byte offset, and then reads the upload until
# SoundCloud has answered. SoundcloudUploadJob does the sending.
class Soundcloud::UploadsController < ApplicationController
  include SoundcloudEndpoint

  wrap_parameters false
  rate_limit to: 120, within: 1.minute, only: :create, with: -> { render_error "Too many uploads. Wait a moment and try again.", :too_many_requests }
  before_action :set_upload, only: %i[ show audio retry ]

  rescue_from(ActiveRecord::RecordNotFound) { render_error "That upload is not in your account.", :not_found }

  def show
    render json: @upload.summary
  end

  # Asking again with the same uid makes no second upload: pressing Upload twice makes one track.
  def create
    if (upload = uploads.find_by(uid: params[:uid].to_s))
      render json: upload.summary
    elsif !connected?
      render_error "Connect to SoundCloud before uploading.", :unprocessable_entity
    elsif another_running?
      render_error "An upload is already running. Wait for it to end.", :conflict
    else
      begin_upload
    end
  rescue ActiveRecord::RecordNotUnique
    render json: uploads.find_by!(uid: params[:uid].to_s).summary
  end

  # A slice of the audio, as raw bytes. One the server already has is answered as if it had
  # just been written, since the page sends a slice again when it did not hear the answer.
  def audio
    offset, length = params[:offset].to_i, request.content_length

    if @upload.receive(request.body, offset: offset, length: length) || @upload.holds?(offset + length)
      render json: @upload.summary
    elsif !@upload.awaiting_audio?
      render_error "This upload is no longer taking audio. Press Upload to send the piece again.", :conflict
    elsif offset + length > @upload.byte_size
      render_error "That is more audio than this upload was created for.", :unprocessable_entity
    else
      render json: { error: "The server has #{@upload.bytes_received} bytes of this upload. Carry on from there.",
                     bytes_received: @upload.bytes_received }, status: :conflict
    end
  end

  # Sends a failed or cut-off upload again from the audio the server kept, with the text and
  # the sharing the panel holds now.
  def retry
    @upload.remove_expired_audio

    if !@upload.can_retry?
      render_error cannot_retry, :conflict
    elsif @upload.send_again(text_params.merge(username: connection&.username))
      render json: @upload.summary
    else
      render_error @upload.errors.full_messages.to_sentence, :unprocessable_entity
    end
  end

  private
    def uploads
      Current.user.soundcloud_uploads
    end

    def set_upload
      @upload = uploads.find_by!(uid: params[:uid])
    end

    def connection
      Current.user.soundcloud_connection
    end

    # One upload runs at a time. One that is still taking audio makes way for this one.
    def another_running?
      SoundcloudUpload.make_way_for_another(Current.user)
      SoundcloudUpload.active_for?(Current.user)
    end

    # Connected, with a sign-in SoundCloud still accepts as far as the server knows.
    def connected?
      connection.present? && !connection.needs_reconnect?
    end

    def begin_upload
      upload = uploads.new(upload_params.merge(username: connection.username))
      upload.cover.attach(params[:cover]) if params[:cover].respond_to?(:tempfile)

      if upload.save
        render json: upload.summary, status: :created
      else
        render_error upload.errors.full_messages.to_sentence, :unprocessable_entity
      end
    end

    def upload_params
      params.permit(:uid, :byte_size, :content_type, :duration).merge(text_params)
    end

    # What the owner edits in the panel.
    def text_params
      params.permit(:title, :description, :sharing, tags: [])
    end

    def cannot_retry
      if @upload.stopped?
        "The server no longer has this piece's audio. Press Upload to send it again."
      else
        "This upload cannot be sent again."
      end
    end
end
