class CreateTripTypes < ActiveRecord::Migration[8.0]
  def change
    create_table :trip_types do |t|
      t.string :name, null: false
      t.decimal :multiplier, precision: 10, scale: 4, null: false

      t.timestamps
    end

    add_index :trip_types, :name, unique: true
  end
end
