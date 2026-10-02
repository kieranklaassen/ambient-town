class CreateSoundcloudConnections < ActiveRecord::Migration[8.1]
  def change
    create_table :soundcloud_connections do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.text :access_token, null: false
      t.text :refresh_token, null: false
      t.datetime :expires_at, null: false
      t.string :redirect_uri, null: false
      t.string :urn
      t.string :username
      t.string :permalink_url
      t.boolean :needs_reconnect, null: false, default: false

      t.timestamps
    end
  end
end
