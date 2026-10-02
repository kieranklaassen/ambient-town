class AddLockVersionToArrangements < ActiveRecord::Migration[8.1]
  # A saved session opened in two places is saved from both: the count says
  # which save a device last saw, so one cannot go over the other unnoticed.
  def change
    add_column :arrangements, :lock_version, :integer, null: false, default: 0
  end
end
