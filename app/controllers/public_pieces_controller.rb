# The public place for published pieces: the list, a piece's own page, and its file and its
# covers, for anyone early access has let in. An audio piece's file is its MP3, which the
# page plays. A playable piece's is the piece itself, which the visitor's browser plays live
# with the instrument's own engine: its page is told where that script is. A playable piece
# published with audio beside it has both, and its page plays either. All of it is behind
# early access with the rest of the site and asks for no sign-in, as the landing page does
# (WelcomesController), and the pages are rendered on the server. Nothing is here but what
# `PublishedPiece.published` finds: a piece that is still arriving, one that was taken down
# and an address nobody was given are all answered as not there.
class PublicPiecesController < InertiaController
  include ServerInFront

  # The place's name. On this side it is written here and in the route's path
  # (config/routes.rb) and nowhere else. The page's side has app/frontend/lib/place.ts.
  TITLE = "The Square"
  LIST_TITLE = "#{TITLE}: pieces made in Ambient Town"
  DESCRIPTION = "Pieces people made in Ambient Town, newest first, for anyone to hear."
  # What the files are sent as is the server's to say, whatever the upload called itself. A
  # piece as Ambient Town saves one is a zip.
  AUDIO_CONTENT_TYPE = "audio/mpeg"
  PIECE_CONTENT_TYPE = "application/zip"
  # The script that plays a playable piece, as the build knows it
  # (app/frontend/entrypoints/playable.ts).
  ENGINE = "playable.ts"

  # On a site that is the owner's alone the sign-in stands in front of these pages and files
  # as it does in front of everything else.
  allow_unauthenticated_access unless: :owner_only?
  layout "public_pieces"
  # A rendering is kept by what the page was given, so a piece that is published or taken
  # down is a new rendering at once. A day is how long one that nobody asks for again stays
  # in the cache, which holds the rate limits too.
  inertia_config ssr_enabled: true, ssr_cache: { expires_in: 1.day }
  before_action :keep_to_one_address
  before_action :set_piece, except: :index

  # A page of the list, newest first. One piece more than a page holds is read, which says
  # whether an older page follows. A page past the end is not there, but for the first: with
  # nothing published the list is there, and empty. Of a cover the list says only whether
  # there is one, so its attachment is read and its file's record is not.
  def index
    return redirect_to public_pieces_path if params[:page] == "1"

    page = params.fetch(:page, 1).to_i
    pieces = PublishedPiece.published.newest_first.includes(:user, :cover_attachment, :cover_small_attachment)
      .offset((page - 1) * PublishedPiece::PER_PAGE).limit(PublishedPiece::PER_PAGE + 1).to_a
    return not_there if pieces.empty? && page > 1

    @title = page == 1 ? LIST_TITLE : "#{LIST_TITLE}, page #{page}"
    @description = DESCRIPTION
    @address = page == 1 ? public_pieces_url : public_pieces_page_url(page)

    render inertia: "public-pieces/index", props: {
      title: @title, pieces: pieces.first(PublishedPiece::PER_PAGE).map { |piece| summary(piece) },
      page: page, older: pieces.size > PublishedPiece::PER_PAGE, newer: page > 1
    }
  end

  # A piece's own page. Its head is what a link's preview is made of: the piece's title and
  # its maker's name, what the piece says of itself or, where it says nothing, who made it,
  # and its cover where it has one. A playable piece's page is given the address of the
  # script that plays it, as this build named it. The page asks for that script only when
  # it is there to play such a piece, so an audio piece's page is given none, and the list,
  # which leads to pieces of both kinds, never is.
  def show
    piece = summary(@piece)

    @title = "#{[ piece[:title], piece[:by] ].compact.join(" by ")} · #{TITLE}"
    @description = piece[:description].presence || made_by(piece[:by], playable: @piece.playable?)
    @address = public_piece_url(@piece.slug)
    @cover = public_piece_cover_url(@piece.slug) if piece[:cover]

    props = { title: @title, piece: piece }
    props[:engine] = helpers.vite_asset_path(ENGINE) if @piece.playable?

    render inertia: "public-pieces/show", props: props
  end

  # The path that is sent is the server's own, the pieces' folder, the account's number and
  # the row's (PublishedPiece#audio_path): nothing a visitor or the publishing page wrote is
  # in it. A playable piece has audio to send only where some was published beside it: what
  # is heard of it otherwise is made in the browser.
  def audio
    return not_there unless @piece.audio?

    send_stored @piece.audio_path, type: AUDIO_CONTENT_TYPE, filename: "#{@piece.slug}.mp3"
  end

  # A playable piece's own file, at a path the server made in the same way. The script that
  # plays the piece reads it from this address. It is sent as a file to save, named as a
  # piece is when Ambient Town saves one, so a visitor who opens the address has a file the
  # instrument opens. An audio piece has no such file.
  def file
    return not_there unless @piece.playable?

    send_stored @piece.path, type: PIECE_CONTENT_TYPE, filename: "#{@piece.slug}.ambient", disposition: "attachment"
  end

  def cover
    send_cover @piece.cover
  end

  def small_cover
    send_cover @piece.cover_small
  end

  private
    # Someone sent a link to a piece, or to the list, is brought back to that page by the
    # code. A file has no page at its address to come back to.
    def after_early_access_url
      request.url if action_name.in?(%w[ index show ])
    end

    # The pages are words and pictures. Where the site asks for no code they are read by more
    # than browsers: what makes the preview of a link calls itself whatever it likes, and
    # then fetches the cover. An old browser that is given the page is given its sound too.
    def for_any_browser?
      true
    end

    # Nothing here is sent with a token, so none is made: making one starts a session, and a
    # reader that keeps no cookies would be sent that and the token with every page and file.
    def protect_against_forgery?
      false
    end

    # A kept rendering is found by what the page was asked with, its address included, so
    # each address is written one way (WelcomesController): with a query, a slash at its end
    # or two where one goes, it is sent to the address the router read it as.
    def keep_to_one_address
      redirect_to request.path unless request.original_fullpath == request.path
    end

    def set_piece
      @piece = PublishedPiece.published.find_by(slug: params[:slug]) or not_there
    end

    # The site's plain page for an address that leads nowhere, and never a page of this
    # place: that would be rendered and kept, once for every address someone made up.
    def not_there
      render file: Rails.public_path.join("404.html"), status: :not_found, layout: false
    end

    # What anyone is shown of a piece, with where its page, its files and its covers are. A
    # file is under the name of what it is: an audio piece has `audio` and no `file`, a
    # playable piece the other way round, and a playable piece with audio beside it both.
    def summary(piece)
      piece.public_summary.merge(
        path: public_piece_path(piece.slug),
        audio: (public_piece_audio_path(piece.slug) if piece.audio?),
        file: (public_piece_file_path(piece.slug) if piece.playable?),
        cover: (public_piece_cover_path(piece.slug) if piece.cover.attached?),
        coverSmall: (public_piece_small_cover_path(piece.slug) if piece.cover_small.attached?)
      )
    end

    # What is said of a piece that has no words of its own. A preview is where a visitor
    # first learns that a piece is one to play with and not only to hear.
    def made_by(name, playable:)
      piece = playable ? "A playable piece" : "A piece"

      name ? "#{piece} by #{name}, made in Ambient Town." : "#{piece} made in Ambient Town."
    end

    def send_cover(cover)
      return not_there unless cover.attached?

      send_stored cover.service.path_for(cover.key), type: PublishedPiece::COVER_CONTENT_TYPE, filename: "#{@piece.slug}.jpg"
    end

    # One of a piece's files, as the type the server gives it, and named after the piece's
    # address for someone who saves it, never after the row. Its audio and its covers are
    # played and shown in the page they are on, so a file is sent inline unless the action
    # says otherwise: a playable piece's own file is sent as one to save. Behind the server
    # that stands in front in production, that server sends it, and any part of it that is
    # asked for: `hand_to_the_server_in_front` marks the request when there is one. Where
    # there is none, in development and in a check with a headless browser, the app sends the
    # part itself: a player seeks by asking for the bytes from where it was moved to. Nothing
    # here tells a cache it may keep the file for others, so none holds a piece past the day
    # it was taken down. That a browser is not to guess the type is among the headers Rails
    # puts on every answer.
    def send_stored(path, type:, filename:, disposition: "inline")
      return not_there unless File.file?(path)

      hand_to_the_server_in_front
      if request.get_header("sendfile.type")
        send_file path, type: type, filename: filename, disposition: disposition
      else
        send_asked_part_of path, type: type, filename: filename, disposition: disposition
      end
    end

    # The part of a file that was asked for, or all of it, as Rack reads one out. A part that
    # is past the file's end is answered as that. Rack marks such an answer for a router to
    # pass to its next route, which here would say that the address is not there.
    def send_asked_part_of(path, type:, filename:, disposition:)
      said = { "content-type" => type, "accept-ranges" => "bytes",
               "content-disposition" => ActionDispatch::Http::ContentDisposition.format(disposition: disposition, filename: filename) }
      status, headers, body = Rack::Files.new(nil, said).serving(request, path.to_s)

      response.status = status
      response.headers.merge! headers.except("x-cascade")
      self.response_body = body
    end
end
