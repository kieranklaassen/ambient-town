# The landing page: what the instrument is, and where to leave an address for an invite.
# It is behind early access with the rest of the site, at an address of its own, and asks
# for no sign-in. It is rendered on the server (app/frontend/ssr/ssr.tsx). It says the same
# to everyone but for two things: the piece on the field of its first picture, which is
# drawn by lot for each visit, and whether there is a Mac app to download. A rendering is
# kept for each of those and handed out again: it is found by everything the page was
# handed (InertiaRails::SSRRenderer), so a page that links to the download is never the one
# kept for a site that has none.
class WelcomesController < InertiaController
  TITLE = "Ambient Town: paint sound onto a slow loop"
  DESCRIPTION = "An instrument for ambient music, in the browser and on the Mac. Paint sounds onto a looping field: " \
    "each one sounds under the brush, stays where you put it, and comes round with every pass."

  # How many pieces the page has to show and play (app/frontend/pages/welcome/pieces). The
  # page counts round whatever number it is given, so the draw is made here without the file.
  PIECES = 20

  # On a site that is the owner's alone the sign-in stands in front of this page as it does
  # in front of every other.
  allow_unauthenticated_access unless: :owner_only?
  layout "welcome"
  inertia_config ssr_enabled: true, ssr_cache: true
  before_action :keep_to_one_address

  def show
    render inertia: "welcome/show", props: { piece: rand(PIECES), macApp: mac_app }
  end

  private
    # Where the Mac app is downloaded, once there is a disk image. Whoever reads this page is
    # past early access, and so is someone the app is for. Until there is an image the page
    # says only that the app exists.
    def mac_app
      { url: download_path } if DesktopBuild.latest
    end

    # Someone sent a link to this page is brought back to it by the code.
    def after_early_access_url
      welcome_url
    end

    # The page is words and pictures, sent whole. Where the site asks for no code it is read
    # by more than browsers: what makes the preview of a link calls itself whatever it likes,
    # a Safari of ten years ago among them. All of them get the page.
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
