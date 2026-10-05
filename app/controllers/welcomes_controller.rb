# What a visitor is shown before they have been let in: what the instrument is, and where
# to leave an address for an invite. It stands in front of early access and asks for
# nothing. It is the one page rendered on the server (app/frontend/ssr/ssr.tsx), and since
# it says the same to everyone, a rendering is kept and handed out again.
class WelcomesController < InertiaController
  TITLE = "Ambient Town: paint sound onto a slow loop"
  DESCRIPTION = "An instrument for ambient music, in the browser and on the Mac. Paint sounds onto a looping field: " \
    "each one sounds under the brush, stays where you put it, and comes round with every pass."

  allow_without_early_access
  allow_unauthenticated_access
  layout "welcome"
  inertia_config ssr_enabled: true, ssr_cache: true
  before_action :drop_query

  def show
    render inertia: "welcome/show", props: { inside: early_access? }
  end

  private
    # The page is words and pictures, sent whole, and it is read by more than browsers: what
    # makes the preview of a link calls itself whatever it likes, a Safari of ten years ago
    # among them. All of them get the page.
    def for_any_browser?
      true
    end

    # A kept rendering is found by what the page was asked with, its address included. The
    # page takes no query, so one is dropped: any number of made-up addresses stay one page,
    # and one kept rendering.
    def drop_query
      redirect_to request.path if request.query_string.present?
    end
end
