# The way a file on the server's disk is handed to the server that stands in front of the
# app, for whatever sends one: an account's audio and builds (AccountEndpoint) and a published
# piece's audio and covers (PublicPiecesController).
module ServerInFront
  extend ActiveSupport::Concern

  private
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
