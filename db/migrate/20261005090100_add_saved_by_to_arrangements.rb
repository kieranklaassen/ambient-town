class AddSavedByToArrangements < ActiveRecord::Migration[8.1]
  # A piece that is shared is saved by more than one account. Who made the last save, and
  # which save that was; and the last save its owner made, which is the one a build from
  # before this is shown in the owner's list. All three are plain numbers that nothing
  # depends on: an earlier build runs on them, and removing a user rebuilds nothing.
  def up
    add_column :arrangements, :saved_by_id, :integer
    add_column :arrangements, :saved_by_revision, :integer
    add_column :arrangements, :own_revision, :integer
  end

  # SQLite takes columns out by building the table again, and the table built again counts
  # its ids on from the highest row that is left. A piece that was deleted would hand its id
  # to the next one saved, and a browser may still hold a link to that id. So the count is
  # read before and written back after, in the migration's own transaction.
  def down
    counted = select_value("SELECT seq FROM main.sqlite_sequence WHERE name = 'arrangements'")

    remove_columns :arrangements, :saved_by_id, :saved_by_revision, :own_revision

    if counted
      execute "DELETE FROM main.sqlite_sequence WHERE name = 'arrangements'"
      execute "INSERT INTO main.sqlite_sequence (name, seq) VALUES ('arrangements', #{Integer(counted)})"
    end
  end
end
