class CreateArrangements < ActiveRecord::Migration[8.1]
  def change
    create_table :arrangements do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.json :score, null: false
      t.json :made, null: false, default: []

      t.timestamps
    end

    add_index :arrangements, %i[ user_id name ], unique: true
  end
end
