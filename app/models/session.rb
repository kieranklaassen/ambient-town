class Session < ApplicationRecord
  # What a device token is signed for, so that no other signed id of a session passes for one.
  DEVICE = :device

  belongs_to :user

  # The session a device's token names, or nil: for a token that was not made
  # here, and for one whose session was since ended.
  def self.for_device(token)
    find_signed(token, purpose: DEVICE)
  end

  # What the desktop app sends with every request in place of the cookie a
  # browser keeps. It is good for as long as the session is: signing out, on
  # the device or by deleting the row, ends it.
  def device_token
    signed_id(purpose: DEVICE)
  end
end
