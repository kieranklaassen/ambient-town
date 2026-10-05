# What the landing page's layout needs of the build: its stylesheet as text, and its typeface.
module WelcomeHelper
  STYLESHEET = "welcome.css"
  TYPEFACE = /url\(([^)]*jost-latin-wght-normal[^)]*\.woff2)\)/
  # A build's files are named by what is in them, so one read lasts as long as the process.
  STYLESHEETS = Hash.new { |read, path| read[path] = Rails.public_path.join(path.delete_prefix("/")).read }

  # The stylesheet, written into the page itself: it is small, and one asked for separately
  # would hold the first paint for another round trip. While Vite's dev server runs it is a
  # link instead, so an edit shows without a reload.
  def welcome_styles
    if ViteRuby.instance.dev_server_running?
      vite_stylesheet_tag STYLESHEET
    else
      tag.style welcome_stylesheet.html_safe
    end
  end

  # Asks for the typeface before the stylesheet has been read, so the first words are set in
  # it. Fonts are fetched without credentials, which is what crossorigin says here.
  def welcome_typeface_tag
    return if ViteRuby.instance.dev_server_running?

    if (path = welcome_stylesheet[TYPEFACE, 1])
      tag.link rel: "preload", as: "font", type: "font/woff2", href: path.delete(%q('")), crossorigin: "anonymous"
    end
  end

  private
    def welcome_stylesheet
      STYLESHEETS[vite_asset_path(STYLESHEET)]
    end
end
