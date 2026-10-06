# The set player (docs/player.md): the page that goes in a frame and plays a piece for the
# page that holds it. Here that is the town (TownsController), a page of this site: a frame
# on another site is refused, as every page of this one is.
class PlayersController < ApplicationController
  include StandalonePage

  def show
    render_standalone "player", entrypoint: "player"
  end
end
