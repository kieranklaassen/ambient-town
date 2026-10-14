# The picture a link's preview shows of the site: the landing page, the Square and the radio
# name it in their heads (layouts/welcome, public_pieces and radio). It is answered here, at
# the address it had as a file of the build's, so that it is behind early access with the
# pages that name it: a file in public/ is sent by the server in front before the app is
# asked, to anyone.
class WelcomePicturesController < ApplicationController
  include ServerInFront

  PICTURE = Rails.root.join("lib/pictures/welcome.jpg")
  CONTENT_TYPE = "image/jpeg"

  # On a site that is the owner's alone the sign-in stands in front of the picture as it
  # does in front of the pages that name it.
  allow_unauthenticated_access unless: :owner_only?

  # Nothing tells a cache it may keep the picture for others: the server in front keeps what
  # it is told it may, and would hand it to a browser that has not been let in.
  def show
    hand_to_the_server_in_front
    send_file PICTURE, type: CONTENT_TYPE, disposition: "inline"
  end

  private
    # Where the site asks for no code, what makes the preview of a link fetches the picture,
    # and calls itself whatever it likes.
    def for_any_browser?
      true
    end
end
