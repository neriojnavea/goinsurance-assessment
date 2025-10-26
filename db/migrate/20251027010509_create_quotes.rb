class CreateQuotes < ActiveRecord::Migration[8.0]
  def change
    create_table :quotes do |t|
      t.string :uuid, limit: 10, null: false
      t.string :trip_type, limit: 20, null: false
      t.date :start_date, null: false
      t.date :end_date
      t.bigint :max_trip_length_id
      t.boolean :cruise_selected, default: false
      t.string :session_id, null: false

      t.timestamps
    end

    add_index :quotes, :uuid, unique: true
    add_index :quotes, :session_id
    add_index :quotes, :created_at

    add_foreign_key :quotes, :max_trip_lengths, column: :max_trip_length_id
  end
end
