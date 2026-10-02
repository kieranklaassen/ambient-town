# Posts a staged piece to SoundCloud as a track, then sets its cover. Creating a track cannot
# be repeated safely, so nothing here is tried twice: however it ends, the upload says so and
# the owner decides whether to send it again.
class SoundcloudUploadJob < ApplicationJob
  RECONNECT = "SoundCloud no longer accepts the sign-in. Connect again, then send it again."

  # The track post got no clear answer, so SoundCloud may have made the track all the same.
  class Unsure < StandardError; end

  def perform(upload)
    if upload.claim
      publish upload
    elsif upload.claimed?
      # Another job took it and never said how it ended, as when a deploy stops one halfway.
      upload.interrupt
    end
  end

  private
    def publish(upload)
      client = Soundcloud::Client.new(access_token: connection_of(upload).fresh_access_token)
      upload.made create_track(upload, client)
      upload.complete cover_status_after(upload, client)
    rescue Soundcloud::Unauthorized
      upload.user.soundcloud_connection&.require_reconnect
      upload.fail_with RECONNECT
    rescue Soundcloud::Error => error
      # SoundCloud said no, or was never reached: no track was made.
      upload.fail_with error.message
    rescue Unsure
      upload.interrupt
    rescue StandardError => error
      Rails.error.report error
      upload.interrupt
    end

    def connection_of(upload)
      upload.user.soundcloud_connection || raise(Soundcloud::Unauthorized)
    end

    def create_track(upload, client)
      client.create_track(path: upload.staged_path, title: upload.title, description: upload.description,
        tags: upload.tags, sharing: upload.sharing) { upload.keep_alive }
    rescue Soundcloud::Refused, Soundcloud::Unreachable => error
      raise unless unanswered?(error)
      raise Unsure
    end

    # A connection lost after the request began to leave, or an error on SoundCloud's side.
    # Neither proves that no track was made.
    def unanswered?(error)
      error.is_a?(Soundcloud::Unreachable) ? error.cut_off? : error.status >= 500
    end

    # The audio is up whatever becomes of the cover: one that SoundCloud will not take, or
    # that cannot be sent, is left off.
    def cover_status_after(upload, client)
      return "none" unless upload.cover.attached?

      client.set_cover(urn: upload.urn, image: upload.cover.download, sharing: upload.sharing)
      "attached"
    rescue StandardError => error
      Rails.logger.warn "SoundCloud took the audio of upload #{upload.id} but not its cover: #{error.class}"
      "skipped"
    end
end
