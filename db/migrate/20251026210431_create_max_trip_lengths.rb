class CreateMaxTripLengths < ActiveRecord::Migration[8.0]
  def change
    create_table :max_trip_lengths do |t|
      t.integer :days, null: false
      t.decimal :multiplier, precision: 10, scale: 4, null: false

      t.timestamps
    end

    add_index :max_trip_lengths, :days, unique: true
  end
end
