class CreateTravelers < ActiveRecord::Migration[8.0]
  def change
    create_table :travelers do |t|
      t.bigint :quote_id, null: false
      t.string :name, null: false
      t.date :date_of_birth, null: false
      t.string :email
      t.string :mobile, limit: 50
      t.boolean :is_lead, default: false
      t.integer :age_at_quote, null: false

      t.timestamps
    end

    add_index :travelers, :quote_id
    add_index :travelers, :is_lead

    add_foreign_key :travelers, :quotes, on_delete: :cascade
  end
end
