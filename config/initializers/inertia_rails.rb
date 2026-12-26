# frozen_string_literal: true

InertiaRails.configure do |config|
  config.version = ViteRuby.digest
  config.encrypt_history = true
  config.always_include_errors_hash = true
  config.use_script_element_for_initial_page = true
  config.use_data_inertia_head_attribute = true

  # Server-side rendering, for the landing page alone: every other controller turns it off
  # (ApplicationController). In production Puma keeps the Node process that renders beside
  # itself (config/puma.rb) and asks it on this machine only; in development Vite's dev
  # server renders, and is found without being named. Where there is no bundle to run, as
  # in tests and on a checkout that has not built one, or where the process is not
  # answering, the page goes out as every other page does and the browser renders it.
  config.ssr_enabled = true
  config.ssr_bundle = Rails.root.join("public/vite-ssr/ssr.js").to_s
  config.ssr_url = "http://127.0.0.1:13714" unless Rails.env.development?
end

# The gem waits ten seconds for each read from the render process. One that is up and not
# answering would keep each visitor at the front door that long, and a Puma thread with them.
# Past this long in all the page goes out for the browser to render, as it does when the
# process is not there at all, and so it does when a rendering cannot be read or cannot be
# kept. The gem does that for its own error and for no other.
module RenderedWithinAMoment
  mattr_accessor :patience, default: 2.seconds

  def render
    super
  rescue StandardError => e
    handle_error(InertiaRails::SSRError.new(e.message, type: "connection"))
  end

  private
    def request
      Timeout.timeout(RenderedWithinAMoment.patience) { super }
    end
end

InertiaRails::SSRRenderer.prepend RenderedWithinAMoment

# A page left open across a deploy asks with the version of an older build, and is told to load
# afresh. Told the new version as well, Inertia's client leaves out that load for every
# router.reload, and the page keeps the props of whoever was signed in before.
module StalePagesLoadAfresh
  private
    def force_refresh
      super.tap { |_status, headers, _body| headers.delete("X-Inertia-Version") }
    end
end

InertiaRails::Middleware::InertiaRailsRequest.prepend StalePagesLoadAfresh
