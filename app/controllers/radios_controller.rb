# The radio: a page that plays every piece published on the public place, one into the next,
# without end, and the list of those pieces. An audio piece is played from its file, and so
# is a playable piece that was published with audio beside it. A playable piece with none is
# played live in the listener's browser, as its own page plays it, so the page is told
# where the script that does that is. The page draws the order and fades one piece into the
# next. The server hands over the page and the list and nothing else: the files and the
# covers are fetched where the public place keeps them (PublicPiecesController). All of it
# is behind early access and asks for no sign-in, as that place does. Unlike it, the page
# is not rendered on the server: it is a canvas and a sound, and there is nothing to read
# before its script arrives.
class RadiosController < InertiaController
  TITLE = "Ambient Town Radio"
  # The sentence begins with the public place's name, which is written there as a title is.
  DESCRIPTION = "#{PublicPiecesController::TITLE} as a radio: every piece published there, played one into the next, without end."
  # The most pieces the radio is handed, newest first. The list goes out whole with the
  # page, and again each time the page asks for it, so it has an end: past this many, the
  # oldest are not played.
  PIECE_LIMIT = 500

  # On a site that is the owner's alone the sign-in stands in front of the page and its list
  # as it does in front of everything else.
  allow_unauthenticated_access unless: :owner_only?
  layout "radio"
  before_action :keep_to_one_address

  # The page, with the list it starts from and where the rest is: the list to ask for again,
  # the public place and the front door, and the script that plays a playable piece, as this
  # build named it. The page asks for that script only once such a piece is to play.
  def show
    @title = TITLE
    @description = DESCRIPTION
    @address = RadioAddress.matches?(request) ? root_url : radio_url

    render inertia: "radio/show", props: {
      title: @title, **on_air, list: radio_pieces_path, square: site + public_pieces_path, home: site + root_path,
      engine: helpers.vite_asset_path(PublicPiecesController::ENGINE)
    }
  end

  # The same list again, which the page asks for now and then while it plays: a piece
  # published since joins, and one taken down leaves. It is plain JSON, and not the page's
  # own props asked for again through Inertia: a request made across a deploy is answered by
  # Inertia with a full page load, and that would stop the music.
  def pieces
    render json: on_air
  end

  private
    # The code is given at the site's own address, and what a browser keeps of it is kept
    # for that address: at the radio's own (RadioAddress) no browser has it. So one that is
    # asked for the code there is sent to the radio's page at the site, which plays for a
    # browser that has been let in and asks the others.
    def request_early_access
      return super unless action_name == "show" && RadioAddress.matches?(request)

      redirect_to site + radio_path, allow_other_host: true
    end

    # Someone sent a link to the radio is brought back to it by the code.
    def after_early_access_url
      radio_url if action_name == "show"
    end

    # The head says what the radio is. Where the site asks for no code it is read by more
    # than browsers: what makes the preview of a link calls itself whatever it likes. An old
    # browser is given the page too, and plays what it can.
    def for_any_browser?
      true
    end

    # Nothing here is sent with a token, so none is made: making one starts a session, and a
    # listener that keeps no cookies would be sent that and the token with the page, and
    # again with every list.
    def protect_against_forgery?
      false
    end

    # Each address is written one way, as the public place's are (PublicPiecesController): with
    # a query, a slash at its end or two where one goes, it is sent to the address the router
    # read it as. No rendering is kept here to be found by its address, but the head names one
    # address for the page, and that is then the only one it answers at.
    def keep_to_one_address
      redirect_to request.path unless request.original_fullpath == request.path
    end

    # Where the rest of the site is, before a path: nothing at the site's own host, and that
    # host at the radio's own address (RadioAddress), where only the radio answers. The list,
    # the audio and the covers are asked for where the page stands, and are left as paths.
    def site
      RadioAddress.matches?(request) ? RadioAddress.site(request) : ""
    end

    # What the radio plays: the published pieces, newest first, in two lists, and of each
    # piece only what the page says while it plays, with where its page, its covers and the
    # one thing the radio plays of it are. `pieces` are the ones there is audio of, which
    # the radio plays: an audio piece, and a playable piece published with audio beside it.
    # `playable` are the playable pieces with none, each with `file`, the piece itself,
    # which the page plays live.
    #
    # They are two lists for the pages that were open before a playable piece was played
    # here, and are still playing: such a page asks for this list every few minutes, reads
    # `pieces` alone, and takes every piece in it for a file. It is handed what it always was.
    def on_air
      published = PublishedPiece.published.newest_first.includes(:user, :cover_attachment, :cover_small_attachment).limit(PIECE_LIMIT)
      heard, played = published.partition(&:audio?)
      {
        pieces: heard.map { |piece| listed(piece).merge(audio: public_piece_audio_path(piece.slug)) },
        playable: played.map { |piece| listed(piece).merge(audio: nil, file: public_piece_file_path(piece.slug)) }
      }
    end

    # Of a cover the list says only whether there is one, so its attachment is read and its
    # file's record is not.
    def listed(piece)
      piece.public_summary.slice(:slug, :title, :by, :durationSec).merge(
        path: site + public_piece_path(piece.slug),
        cover: (public_piece_cover_path(piece.slug) if piece.cover.attached?),
        coverSmall: (public_piece_small_cover_path(piece.slug) if piece.cover_small.attached?)
      )
    end
end
