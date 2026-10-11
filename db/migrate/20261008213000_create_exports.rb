class CreateExports < ActiveRecord::Migration[8.1]
  # An export kept in the account: what the page said of the file, how many of its bytes the
  # server holds, and when the whole of it was kept. The audio is an attachment, in the
  # object store where one is set up, and a plain file beside the databases only while it
  # arrives, so no bytes are kept here.
  def change
    create_table :exports do |t|
      t.references :user, null: false, foreign_key: true
      t.string :uid, null: false
      t.string :name, null: false
      t.string :content_type, null: false
      t.bigint :byte_size, null: false
      t.bigint :bytes_received, null: false, default: 0
      t.float :duration, null: false
      t.float :lufs
      t.float :peak
      t.string :piece
      t.string :made_on
      t.datetime :kept_at

      t.timestamps

      t.index %i[ user_id uid ], unique: true
      # An account's list is read newest first.
      t.index %i[ user_id kept_at id ]
    end
  end
end
