class Session < ApplicationRecord
  # What a device token is signed for, so that no other signed id of a session passes for one.
  DEVICE = :device

  belongs_to :user

  # A socket is let in once, when it opens (ApplicationCable::Connection), so a
  # sign-in that ends has to hang up the ones it opened. They reconnect, and
  # are refused. Only the process the sign-in ends in hears this: the web
  # process, when someone signs out in the app. A new password is given from a
  # console, which is another, and there it is each station's line that finds
  # its sign-in gone, within half a minute (StationChannel).
  after_destroy_commit :hang_up

  # The session a device's token names, or nil: for a token that was not made
  # here, and for one whose session was since ended.
  def self.for_device(token)
    find_signed(token, purpose: DEVICE)
  end

  # What the desktop app sends with every request in place of the cookie a
  # browser keeps. It is good for as long as the session is: signing out, on
  # the device or by deleting the row, ends it.
  def device_token
    signed_id(purpose: DEVICE)
  end

  private
    # Signing out, or a new password, must not fail because the cable could not
    # be reached: the session is gone either way, and a socket this did not
    # reach is closed by the line it is on the next time that looks, half a
    # minute later at most (StationChannel).
    def hang_up
      ActionCable.server.remote_connections.where(current_user: user, current_session: self).disconnect
    rescue StandardError => error
      Rails.logger.error "Could not hang up the sockets of session #{id}: #{error.class}"
    end
end
