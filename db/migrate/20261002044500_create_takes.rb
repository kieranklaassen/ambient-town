class CreateTakes < ActiveRecord::Migration[8.1]
  def change
    create_table :takes do |t|
      t.references :user, null: false, foreign_key: true
      t.string :uid, null: false

      t.timestamps
    end

    add_index :takes, %i[ user_id uid ], unique: true
    add_column :arrangements, :takes, :json, null: false, default: []
  end
end
