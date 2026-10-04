class CreateAgentKeys < ActiveRecord::Migration[8.1]
  def change
    create_table :agent_keys do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.text :api_key, null: false
      t.string :ending, null: false

      t.timestamps
    end
  end
end
