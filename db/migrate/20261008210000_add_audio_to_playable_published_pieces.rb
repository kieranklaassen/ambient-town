class AddAudioToPlayablePublishedPieces < ActiveRecord::Migration[8.1]
  # A playable piece may carry a recording of itself as well: an MP3 beside the piece's own
  # file, for whoever would rather listen than play. How large that MP3 is, and how much of
  # it has arrived. A piece with no size here has no such audio, which is every piece there
  # was before this and every piece a build from before this publishes.
  def up
    add_column :published_pieces, :audio_byte_size, :bigint
    add_column :published_pieces, :audio_bytes_received, :bigint, null: false, default: 0
  end

  # SQLite takes a column out by building the table again, and the table built again counts
  # its ids on from the highest row that is left (AddKindToPublishedPieces). So the count is
  # read before and written back after, in the migration's own transaction. What goes with
  # the columns is which playable pieces have audio beside them: such a piece is left as a
  # playable piece alone, with an MP3 on the disk that nothing leads to. Take that audio off
  # first (DEPLOYING.md).
  def down
    counted = select_value("SELECT seq FROM main.sqlite_sequence WHERE name = 'published_pieces'")

    remove_column :published_pieces, :audio_bytes_received
    remove_column :published_pieces, :audio_byte_size

    if counted
      execute "DELETE FROM main.sqlite_sequence WHERE name = 'published_pieces'"
      execute "INSERT INTO main.sqlite_sequence (name, seq) VALUES ('published_pieces', #{Integer(counted)})"
    end
  end
end
