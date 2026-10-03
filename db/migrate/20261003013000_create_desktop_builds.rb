class CreateDesktopBuilds < ActiveRecord::Migration[8.1]
  def change
    create_table :desktop_builds do |t|
      t.string :filename, null: false
      t.bigint :byte_size, null: false
      t.bigint :bytes_received, null: false, default: 0
      t.string :sha256, null: false
      t.string :version, null: false
      t.string :commit
      t.string :arch, null: false
      t.boolean :notarized, null: false, default: false
      t.datetime :published_at

      t.timestamps
    end

    add_index :desktop_builds, :sha256, unique: true
  end
end
