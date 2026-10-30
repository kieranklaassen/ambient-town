# The picture of a piece in a window of its own (docs/visuals.md): the page the instrument
# opens beside itself for a second screen or a call. It is the static build's page, served
# here; it only paints what the page with the piece sends it, inside the browser, and asks
# this site for nothing but itself.
class ScreensController < ApplicationController
  include StandalonePage

  def show
    render_standalone "screen", entrypoint: "screen"
  end
end
