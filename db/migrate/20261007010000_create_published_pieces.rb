class CreatePublishedPieces < ActiveRecord::Migration[8.1]
  # A piece published to the public place: what the page said of it, how many of its bytes the
  # server holds, and when it became public. Its audio is a plain file beside the databases
  # and its covers are attachments, so no bytes are kept here. A row whose account is gone
  # would be a public piece by nobody, so the account cannot go while it has one: the model
  # removes an account's pieces with it.
  def change
    create_table :published_pieces do |t|
      t.references :user, null: false, foreign_key: true
      t.string :uid, null: false
      t.string :slug, null: false
      t.string :title, null: false
      t.text :description, null: false, default: ""
      t.json :tags, null: false, default: []
      t.float :duration, null: false
      t.bigint :byte_size, null: false
      t.bigint :bytes_received, null: false, default: 0
      t.json :wave, null: false, default: []
      t.datetime :published_at

      t.timestamps

      t.index %i[ user_id uid ], unique: true
      t.index :slug, unique: true
      # The public list is read newest first, and pieces published in the same instant still
      # have one order.
      t.index %i[ published_at id ]
    end
  end
end
