# The line the stations of one account talk on. A station is one open, signed-in
# copy of the app, and all it knows of the others it hears here: who is open,
# which of them plays, and every change to the piece. The server only passes
# messages on, to all of the account's stations or to one, and keeps nothing.
# Each goes out stamped with the station and socket it came from and the
# server's time, so no station can speak as another and all of them read one
# clock.
class StationChannel < ApplicationCable::Channel
  # What a station calls itself, and what it calls each socket it opens. A
  # station's name becomes part of a stream's, so it is held to this.
  ID = /\A[A-Za-z0-9_-]{1,64}\z/

  # Room for a whole compressed piece in one message.
  LIMIT = 4.megabytes

  # A socket is let in once, when it opens, and a sign-in can end where this
  # process is not told: a new password is given from a console, and
  # production's cable passes nothing between processes (Session#hang_up,
  # config/cable.yml). So every half minute each station on the line has its
  # sign-in looked up again, and half a minute is the longest a station stays
  # on the line once its sign-in has ended. One lookup by primary key per open
  # station each time, with nothing remembered from the time before.
  periodically :hang_up_when_signed_out, every: 30.seconds

  # What a station asks to be passed on, to the station it names or, naming
  # none, to every station of the account, itself included.
  def relay(data)
    body, to = data.values_at("body", "to")
    return unless body.is_a?(Hash) && JSON.generate(body).bytesize <= LIMIT
    return unless to.nil? || id?(to)

    broadcast_to line(to), stamped(body)
  end

  # Every public method of a channel is one a station can call, so the rest is private.
  private
    # The account comes from the sign-in the socket was let in by, never from
    # what the page sends: a station hears its own account's stations and no other's.
    def subscribed
      if id?(params[:station]) && id?(params[:sock])
        stream_for line
        stream_for line(params[:station])
      else
        reject
      end
    end

    # A station does not say goodbye, since a socket that drops cannot. The
    # server says it, and names the socket: it may notice a dead socket long
    # after the page opened its next one, and the name is how the page tells
    # that apart from the socket it is on.
    def unsubscribed
      broadcast_to line, stamped({ kind: "gone" }) unless subscription_rejected?
    end

    # Closed in the words a socket that was never signed in is turned away
    # with, so the page opens no other and shows its person signed out. The
    # account's other stations are told it is gone as for any socket that closes.
    def hang_up_when_signed_out
      unless Session.exists?(current_session.id)
        connection.close reason: ActionCable::INTERNAL[:disconnect_reasons][:unauthorized], reconnect: false
      end
    end

    def id?(given)
      given.is_a?(String) && ID.match?(given)
    end

    def line(station = nil)
      station ? [ current_user, station ] : current_user
    end

    def stamped(body)
      { from: params[:station], sock: params[:sock], at: (Time.current.to_f * 1000).round, body: body }
    end
end
