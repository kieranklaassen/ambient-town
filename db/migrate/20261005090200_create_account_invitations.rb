class CreateAccountInvitations < ActiveRecord::Migration[8.1]
  # An invitation is kept by the digest of its token, and one waits for an address at a time.
  # The account it made is a plain number: nothing here stands in the way of removing a user,
  # or of taking this table away again.
  def change
    create_table :account_invitations do |t|
      t.string :email_address, null: false
      t.string :token_digest, null: false, index: { unique: true }
      t.datetime :expires_at, null: false
      t.datetime :accepted_at
      t.integer :user_id

      t.timestamps

      t.index :email_address, unique: true, where: "accepted_at IS NULL"
    end
  end
end
