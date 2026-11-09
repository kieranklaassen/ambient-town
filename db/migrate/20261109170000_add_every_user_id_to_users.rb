class AddEveryUserIdToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :every_user_id, :string
    add_index :users, :every_user_id, unique: true
  end
end
