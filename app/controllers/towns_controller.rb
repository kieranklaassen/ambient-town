# A small town: a game that has a piece played for it by the set player (docs/player.md). It
# is the static build's demo, served here so the landing page can hold it in a frame and
# anyone early access has let in can open it by itself. Its player is this site's
# (PlayersController).
class TownsController < ApplicationController
  include StandalonePage

  def show
    render_standalone "demo", entrypoint: "town"
  end
end
