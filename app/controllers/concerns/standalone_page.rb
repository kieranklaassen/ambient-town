# A page of the static build (standalone/), served by the site: its markup as it stands there,
# with the script the site's own build made of it in place of the one the static build names.
# Such a page is the same for everyone and keeps nothing, so it stands in front of early
# access as the landing page does, and is sent with no cookie.
module StandalonePage
  extend ActiveSupport::Concern

  # The line of a page that names its script, as the static build reads it.
  SCRIPT = %r{<script type="module" src="\./[\w-]+\.ts"></script>}

  included do
    # On a site that is the owner's alone the code and the sign-in stand in front of these
    # pages as they do in front of every other.
    allow_without_early_access unless: :owner_only?
    allow_unauthenticated_access unless: :owner_only?
    before_action :keep_to_one_address
  end

  private
    # Such a page asks for what stands beside it (the town for "./player.html"), so it has
    # one way of writing its address. The router reads one with a slash at its end, or two
    # where one goes, as this page's already, and from there the browser would look beside
    # the wrong place. It is sent to the page's own, with what it was asked with.
    def keep_to_one_address
      redirect_to request.fullpath unless request.original_fullpath == request.fullpath
    end

    def render_standalone(page, entrypoint:)
      markup = Rails.root.join("standalone", "#{page}.html").read
      script = helpers.safe_join([ helpers.vite_client_tag, helpers.vite_typescript_tag(entrypoint) ])
      render html: markup.sub(SCRIPT) { script }.html_safe
    end

    # Nothing on such a page is sent with a token, so none is made for it: making one starts
    # a session, and the page would come with a cookie (WelcomesController).
    def protect_against_forgery?
      false
    end
end
