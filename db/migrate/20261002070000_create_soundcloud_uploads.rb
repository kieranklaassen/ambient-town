class CreateSoundcloudUploads < ActiveRecord::Migration[8.1]
  def change
    create_table :soundcloud_uploads do |t|
      t.references :user, null: false, foreign_key: true
      t.string :uid, null: false
      t.string :title, null: false
      t.text :description, null: false, default: ""
      t.json :tags, null: false, default: []
      t.string :sharing, null: false, default: "private"
      t.bigint :byte_size, null: false
      t.string :content_type, null: false
      t.float :duration, null: false, default: 0
      t.string :status, null: false, default: "receiving"
      t.bigint :bytes_received, null: false, default: 0
      t.datetime :sending_started_at
      t.string :urn
      t.string :permalink_url
      t.string :cover_status, null: false, default: "none"
      t.string :error
      t.string :username

      t.timestamps
    end

    add_index :soundcloud_uploads, %i[ user_id uid ], unique: true
  end
end
