# What a visitor is shown before they have been let in: what the instrument is, and where
# to leave an address for an invite. It stands in front of early access and asks for
# nothing. It is the one page rendered on the server (app/frontend/ssr/ssr.tsx). It says the
# same to everyone but for three things: the piece on the field of its first picture, which
# is drawn by lot for each visit, whether the visitor has been let in, and whether they can
# have the Mac app. A rendering is kept for each of those and handed out again: it is found
# by everything the page was handed (InertiaRails::SSRRenderer), so a page that links to the
# download is never the one kept for a visitor the download is not for.
class WelcomesController < InertiaController
  include MacAppForAnyone

  TITLE = "Ambient Town: paint sound onto a slow loop"
  DESCRIPTION = "An instrument for ambient music, in the browser and on the Mac. Paint sounds onto a looping field: " \
    "each one sounds under the brush, stays where you put it, and comes round with every pass."

  # How many pieces the page has to show and play (app/frontend/pages/welcome/pieces). The
  # page counts round whatever number it is given, so the draw is made here without the file.
  PIECES = 20

  # On a site that is the owner's alone the code and the sign-in stand in front of this page
  # as they do in front of every other: it has no landing page.
  allow_without_early_access unless: :owner_only?
  allow_unauthenticated_access unless: :owner_only?
  layout "welcome"
  inertia_config ssr_enabled: true, ssr_cache: true
  before_action :keep_to_one_address

  def show
    # The last page asked for decides where the code leads (EarlyAccessGate). This one names
    # none, so the code given from here opens the instrument. It is forgotten only where it
    # was written: taking it from a session that has none would start one, and a reader that
    # keeps no cookies (a link's preview, a crawler) would be sent one with every page.
    session.delete(:return_to_after_early_access) if session.key?(:return_to_after_early_access)
    render inertia: "welcome/show", props: { inside: early_access?, piece: rand(PIECES), macApp: mac_app }
  end

  private
    # Where the Mac app is downloaded, for a visitor who can have it: there is a disk image,
    # and it is for anyone or the visitor has been let in. Anyone else is told only that the
    # app exists. The table is asked last, and not at all for a stranger the app is not for.
    def mac_app
      { url: download_path } if may_have_mac_app? && DesktopBuild.latest
    end

    # The page is words and pictures, sent whole, and it is read by more than browsers: what
    # makes the preview of a link calls itself whatever it likes, a Safari of ten years ago
    # among them. All of them get the page.
    def for_any_browser?
      true
    end

    # Nothing on the page is sent with a token: its one form is the invite list's, which asks
    # for none (InviteRequestsController). So none is made for it. Making one starts a
    # session, and a reader that keeps no cookies would be sent that and the token with
    # every page.
    def protect_against_forgery?
      false
    end

    # A kept rendering is found by what the page was asked with, its address included, and
    # that is the address as it was written: with a query, a slash at its end or two where
    # one goes, it would be another page to keep. The router has read such an address as this
    # page's already, so one not written the page's own way is sent there: any number of
    # made-up addresses stay one page, and one kept rendering.
    def keep_to_one_address
      redirect_to request.path unless request.original_fullpath == request.path
    end
end
