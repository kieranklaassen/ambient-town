class AddKindToPublishedPieces < ActiveRecord::Migration[8.1]
  # What a published piece is: "audio", an MP3 that plays as it was rendered, or "playable",
  # the piece itself as a session file, which the visitor's browser plays live. Every piece
  # there was before this is audio, and a build from before this publishes audio and nothing
  # else, so that is what a row is unless it says otherwise.
  def up
    add_column :published_pieces, :kind, :string, null: false, default: "audio"
  end

  # SQLite takes a column out by building the table again, and the table built again counts
  # its ids on from the highest row that is left (AddNameToUsers). A piece that was taken down
  # would hand its id to the next one published, and a piece's file and its covers are found
  # by its id. So the count is read before and written back after, in the migration's own
  # transaction. What goes with the column is which pieces were playable: take those down
  # first (DEPLOYING.md).
  def down
    counted = select_value("SELECT seq FROM main.sqlite_sequence WHERE name = 'published_pieces'")

    remove_column :published_pieces, :kind

    if counted
      execute "DELETE FROM main.sqlite_sequence WHERE name = 'published_pieces'"
      execute "INSERT INTO main.sqlite_sequence (name, seq) VALUES ('published_pieces', #{Integer(counted)})"
    end
  end
end
