class AddUpdateArchivesToDesktopBuilds < ActiveRecord::Migration[8.1]
  # The site keeps two files of the Mac app from here on: "image", the disk image a person
  # downloads, and "update", the archive the app itself fetches to put a newer build in. Every
  # build there was before this is a disk image, and a publish from before this sends a disk
  # image and nothing else, so that is what a row is unless it says otherwise. With the kind
  # come what the app's own look for a newer build goes by: when the build was made, the
  # number its station pairs on (STATION_COMPAT), and how it is signed. A row from before
  # this has none of the three, and is placed by when it was published.
  def up
    add_column :desktop_builds, :kind, :string, null: false, default: "image"
    add_column :desktop_builds, :built_at, :datetime
    add_column :desktop_builds, :compat, :integer
    add_column :desktop_builds, :signed, :string
  end

  # The code from before this knows one file, the disk image, and offers the last one that was
  # published whatever it is. An update archive left in the table would be what the download
  # page offers, under the name of a file that is not there. So the archives go with the
  # column that tells them apart: their rows here, and their files (`<id>.zip` in
  # storage/desktop_builds) by hand, since a migration does not know where a deployment keeps
  # them (DEPLOYING.md).
  #
  # SQLite takes a column out by building the table again, and the table built again counts
  # its ids on from the highest row that is left (AddNameToUsers). A build that was replaced
  # would hand its id to the next one published, and a build's file is found by its id. So the
  # count is read before and written back after, in the migration's own transaction.
  def down
    counted = select_value("SELECT seq FROM main.sqlite_sequence WHERE name = 'desktop_builds'")

    execute "DELETE FROM desktop_builds WHERE kind = 'update'"
    remove_column :desktop_builds, :signed
    remove_column :desktop_builds, :compat
    remove_column :desktop_builds, :built_at
    remove_column :desktop_builds, :kind

    if counted
      execute "DELETE FROM main.sqlite_sequence WHERE name = 'desktop_builds'"
      execute "INSERT INTO main.sqlite_sequence (name, seq) VALUES ('desktop_builds', #{Integer(counted)})"
    end
  end
end
