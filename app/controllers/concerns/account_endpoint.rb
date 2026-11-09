# What the page asks for with `fetch` on the signed-in owner's behalf: answers
# are JSON, and a refusal says why in words the page can show, where a
# redirect to the login page would be of no use.
module AccountEndpoint
  extend ActiveSupport::Concern
  include ServerInFront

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

    # A device whose token has ended is told what a signed-out device is told anywhere else:
    # it has no page to reload, so the app signs its person out and they sign in again.
    def request_device_sign_in
      render_error SIGN_IN, :unauthorized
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
    rescue SystemCallError, ActiveStorage::IntegrityError, *ObjectStore.errors
      not_stored record
    end

    # The row of a kept audio file is written before its bytes are. Where the disk
    # would not take the bytes, or the object store would not, the row goes again: left
    # there, it would say the account has audio that nobody can fetch, and the page would
    # never send it again.
    def not_stored(record)
      record.destroy if record&.persisted?
      render_error NOT_STORED, :insufficient_storage
    end

    # A kept audio file, as bytes to save. One on the server's disk is handed over as the
    # file it is, so the web server in front sends it or Rack reads it a piece at a time:
    # read whole first, a long recording would be held in memory once for every fetch of
    # it. One in the object store is passed on from there a piece at a time (StoredFile).
    # Either way the answer has its length and a part of it can be asked for.
    def send_audio(audio, **options)
      return render_error(ObjectStore::UNREACHABLE, :service_unavailable) unless ObjectStore.reaches?(audio)
      return send_from_the_store(audio, **options) if ObjectStore.holds?(audio)

      hand_to_the_server_in_front
      send_file audio.service.path_for(audio.key), disposition: "attachment", **options
    end

    # The page asks the server and never the store: the bucket stays closed to everyone but
    # the server, an account's audio is reached by its sign-in alone, and a page or an app
    # from before there was a store fetches as it always did. The cost is that the bytes
    # pass through here, and one of the server's threads is held for as long as the
    # download takes.
    def send_from_the_store(audio, type:, filename:)
      size = audio.byte_size
      ranges = Rack::Utils.get_byte_ranges(request.headers["Range"], size)

      if ranges&.empty?
        response.headers["Content-Range"] = "bytes */#{size}"
        return head :range_not_satisfiable
      end

      # One part is sent as that part. Several at once are answered with the whole file,
      # which is what a client that asks for them has to be ready for.
      part = ranges&.one? ? ranges.first : (0..size - 1)
      file = StoredFile.new(audio.blob, part)

      response.headers.merge! "Content-Type" => type, "Content-Length" => part.size.to_s, "Accept-Ranges" => "bytes",
        "Content-Disposition" => ActionDispatch::Http::ContentDisposition.format(disposition: "attachment", filename: filename),
        # The server in front compresses what it does not know to be compressed, and an
        # answer it compresses has neither length nor parts (ServerInFront).
        "Content-Encoding" => "identity",
        # An answer with neither of these is read through to the end and held whole, to
        # work out a tag for it, before its first byte goes out.
        "Last-Modified" => audio.blob.created_at.httpdate, "ETag" => %("#{audio.blob.checksum}")
      response.headers["Content-Range"] = "bytes #{part.begin}-#{part.end}/#{size}" if part.size < size

      self.status = part.size < size ? :partial_content : :ok
      self.response_body = file
    rescue ActiveStorage::FileNotFoundError
      # As far out of reach as a file that is gone from the disk, and answered the same.
      raise ActionController::MissingFile, "not in the object store"
    rescue *ObjectStore.errors
      render_error ObjectStore::UNREACHABLE, :service_unavailable
    end
end
