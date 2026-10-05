# What the tests of the controllers that act on one piece share.
module PieceTestHelper
  # As when its owner deletes the piece while a request for it is under way: once the
  # request has found the piece, and for a person it is shared with their share of it too,
  # and before it reads or writes the piece again.
  def with_the_piece_deleted_once_found(piece, asked_by:)
    found = asked_by.id == piece.user_id ? Arrangement : PieceShare
    gone = false
    delete = lambda do |_found|
      next if gone

      gone = true
      Arrangement.find(piece.id).destroy!
    end
    found.set_callback :find, :after, delete
    yield
  ensure
    found.skip_callback :find, :after, delete
  end
end
