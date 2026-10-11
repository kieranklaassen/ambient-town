class CreateEveryArrivals < ActiveRecord::Migration[8.1]
  def change
    create_table :every_arrivals do |t|
      t.string :email_address, null: false, index: { unique: true }
      t.string :kind, null: false

      t.timestamps
    end
  end
end
