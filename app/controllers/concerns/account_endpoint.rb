# What the page asks for with `fetch` on the signed-in owner's behalf: answers
# are JSON, and a refusal says why in words the page can show, where a
# redirect to the login page would be of no use.
module AccountEndpoint
  extend ActiveSupport::Concern

  SIGN_IN = "Sign in to save sessions and open them again."
  NOT_STORED = "The server could not store that audio, so it is not in your account. Try again."

  included do
    # A device has no page to reload. One that sends or changes something with
    # a token that has ended is told what it is told when it asks for something.
    rescue_from ActionController::InvalidAuthenticityToken do
      device_token? ? request_device_sign_in : render_error("This page is out of date. Reload it and try again.", :unprocessable_entity)
    end
  end

  private
    def request_authentication
      render_error SIGN_IN, :unauthorized
    end

    def render_error(message, status)
      render json: { error: message }, status: status
    end

    # Keeps the audio that was sent for a uid, and answers the uid. Audio that is there
    # under the uid already is left as it is. `created` is the status of an upload that made
    # the row, for an answer that is to say so.
    def keep_audio(record, created: :ok)
      return render json: { uid: record.uid } if record.persisted?

      record.audio.attach(params[:audio]) if params[:audio].respond_to?(:tempfile)
      if record.save
        render json: { uid: record.uid }, status: created
      elsif record.errors.of_kind?(:uid, :taken)
        # Sent twice at once: the other upload went in after this one looked for the audio.
        render json: { uid: record.uid }
      else
        render_error record.errors.full_messages.to_sentence, :unprocessable_entity
      end
    rescue ActiveRecord::RecordNotUnique
      render json: { uid: record.uid }
    rescue SystemCallError, ActiveStorage::IntegrityError
      not_stored record
    end

    # The row of a kept audio file is written before its bytes are. Where the disk
    # would not take the bytes the row goes again: left there, it would say the
    # account has audio that nobody can fetch, and the page would never send it again.
    def not_stored(record)
      record.destroy if record&.persisted?
      render_error NOT_STORED, :insufficient_storage
    end

    # A kept audio file, as bytes to save. It is handed over as the file it is
    # on disk, so the web server in front sends it or Rack reads it a piece at a
    # time: read whole first, a long recording would be held in memory once for
    # every fetch of it. The storage is the disk of config/storage.yml.
    def send_audio(audio, **options)
      hand_to_the_server_in_front
      send_file audio.service.path_for(audio.key), disposition: "attachment", **options
    end

    # In production Thruster stands in front of the app and marks every request as having
    # passed it; a client cannot, since Thruster writes its mark over whatever came. Told the
    # path of a file, it sends the file itself: the answer has its length, a part of it can be
    # asked for, so a download that was cut off carries on where it stopped, and no thread of
    # the app waits on a slow connection. Rack would read the whole file out through Ruby, and
    # start over. Thruster also compresses what it does not know to be compressed, a recording
    # or a disk image included, and an answer it compresses has neither length nor parts.
    # Saying the bytes go out as they are stops it.
    def hand_to_the_server_in_front
      return unless request.headers["X-Sendfile-Type"] == "X-Sendfile"

      request.set_header "sendfile.type", "X-Sendfile"
      response.headers["Content-Encoding"] = "identity"
      response.headers["Accept-Ranges"] = "bytes"
    end
end
