class CreateQuoteDestinations < ActiveRecord::Migration[8.0]
  def change
    create_table :quote_destinations do |t|
      t.bigint :quote_id, null: false
      t.bigint :destination_id, null: false

      t.timestamp :created_at, null: false, default: -> { 'CURRENT_TIMESTAMP' }
    end

    add_index :quote_destinations, :quote_id
    add_index :quote_destinations, :destination_id
    add_index :quote_destinations, [:quote_id, :destination_id], unique: true, name: 'index_quote_destinations_on_quote_and_destination'

    add_foreign_key :quote_destinations, :quotes, on_delete: :cascade
    add_foreign_key :quote_destinations, :destinations, on_delete: :cascade
  end
end
