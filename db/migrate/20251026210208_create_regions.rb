class CreateRegions < ActiveRecord::Migration[8.0]
  def change
    create_table :regions do |t|
      t.integer :zone_number, null: false
      t.decimal :destination_multiplier, precision: 10, scale: 4, null: false
      t.decimal :cruise_amount, precision: 10, scale: 2, null: false
      t.decimal :snow_per_day_amount, precision: 10, scale: 2, null: false

      t.timestamps
    end

    add_index :regions, :zone_number, unique: true
  end
end
