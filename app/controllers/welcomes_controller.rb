# What a visitor is shown before they have been let in: what the instrument is, and where
# to leave an address for an invite. It stands in front of early access and asks for
# nothing. It is the one page rendered on the server (app/frontend/ssr/ssr.tsx), and since
# it says the same to everyone, a rendering is kept and handed out again.
class WelcomesController < InertiaController
  TITLE = "Ambient Town: paint sound onto a slow loop"
  DESCRIPTION = "An instrument for ambient music, in the browser and on the Mac. Paint sounds onto a looping field: " \
    "each one sounds under the brush, stays where you put it, and comes round with every pass."

  # On a site that is the owner's alone the code and the sign-in stand in front of this page
  # as they do in front of every other: it has no landing page.
  allow_without_early_access unless: :owner_only?
  allow_unauthenticated_access unless: :owner_only?
  layout "welcome"
  inertia_config ssr_enabled: true, ssr_cache: true
  before_action :keep_to_one_address

  def show
    # The last page asked for decides where the code leads (EarlyAccessGate). This one names
    # none, so the code given from here opens the instrument.
    session.delete(:return_to_after_early_access)
    render inertia: "welcome/show", props: { inside: early_access? }
  end

  private
    # The page is words and pictures, sent whole, and it is read by more than browsers: what
    # makes the preview of a link calls itself whatever it likes, a Safari of ten years ago
    # among them. All of them get the page.
    def for_any_browser?
      true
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
