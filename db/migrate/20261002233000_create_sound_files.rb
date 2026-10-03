class CreateSoundFiles < ActiveRecord::Migration[8.1]
  def change
    create_table :sound_files do |t|
      t.references :user, null: false, foreign_key: true
      t.string :uid, null: false
      t.timestamps
      t.index %i[ user_id uid ], unique: true
    end

    add_column :arrangements, :files, :json, default: [], null: false
  end
end
