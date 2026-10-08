# What the layouts of the pages in front of early access need of the build: a stylesheet as
# text, and the typeface. The landing page's layout asks for its own, and the public place's
# (layouts/public_pieces) and the radio's (layouts/radio) for the landing page's and then
# their own.
module WelcomeHelper
  STYLESHEET = "welcome.css"
  TYPEFACE = /url\(([^)]*jost-latin-wght-normal[^)]*\.woff2)\)/
  # A build's files are named by what is in them, so one read lasts as long as the process.
  STYLESHEETS = Hash.new { |read, path| read[path] = Rails.public_path.join(path.delete_prefix("/")).read }

  def welcome_styles
    inline_stylesheet STYLESHEET
  end

  # A stylesheet of the build, written into the page itself: it is small, and one asked for
  # separately would hold the first paint for another round trip. While Vite's dev server
  # runs it is a link instead, so an edit shows without a reload.
  def inline_stylesheet(name)
    if ViteRuby.instance.dev_server_running?
      vite_stylesheet_tag name
    else
      tag.style built_stylesheet(name).html_safe
    end
  end

  # Asks for the typeface before the stylesheet has been read, so the first words are set in
  # it. Fonts are fetched without credentials, which is what crossorigin says here.
  def welcome_typeface_tag
    return if ViteRuby.instance.dev_server_running?

    if (path = built_stylesheet(STYLESHEET)[TYPEFACE, 1])
      tag.link rel: "preload", as: "font", type: "font/woff2", href: path.delete(%q('")), crossorigin: "anonymous"
    end
  end

  private
    def built_stylesheet(name)
      STYLESHEETS[vite_asset_path(name)]
    end
end
