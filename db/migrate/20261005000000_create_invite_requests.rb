class CreateInviteRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :invite_requests do |t|
      t.string :email_address, null: false, index: { unique: true }

      t.timestamps
    end
  end
end
