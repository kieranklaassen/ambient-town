class CreatePieceShares < ActiveRecord::Migration[8.1]
  # A piece shared with an email address: one row for a piece and an address. The piece, its
  # owner and the account that opened it are plain numbers. A row is kept after its piece is
  # gone, to say that the share ended, and nothing here stands in the way of removing a user
  # or a piece, or of taking this table away again.
  def change
    create_table :piece_shares do |t|
      t.integer :arrangement_id, null: false
      t.integer :owner_id, null: false
      t.string :email_address, null: false, index: true
      t.integer :member_id, index: true
      t.datetime :shared_at, null: false
      t.datetime :opened_at
      t.datetime :ended_at

      t.index %i[ arrangement_id email_address ], unique: true
    end
  end
end
