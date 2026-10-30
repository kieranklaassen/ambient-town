class AddNameToUsers < ActiveRecord::Migration[8.1]
  # What other people are shown of an account, in place of its address. An account from
  # before this has none until its person gives one.
  def up
    add_column :users, :name, :string
  end

  # SQLite takes a column out by building the table again, and the table built again counts
  # its ids on from the highest row that is left. An account that was removed would hand its
  # id to the next one made, and an account is known by a digest of its id. So the count is
  # read before and written back after, in the migration's own transaction.
  def down
    counted = select_value("SELECT seq FROM main.sqlite_sequence WHERE name = 'users'")

    remove_column :users, :name

    if counted
      execute "DELETE FROM main.sqlite_sequence WHERE name = 'users'"
      execute "INSERT INTO main.sqlite_sequence (name, seq) VALUES ('users', #{Integer(counted)})"
    end
  end
end
