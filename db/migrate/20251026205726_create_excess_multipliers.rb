class CreateExcessMultipliers < ActiveRecord::Migration[8.0]
  def change
    create_table :excess_multipliers do |t|
      t.integer :amount, null: false
      t.decimal :multiplier, precision: 10, scale: 4, null: false

      t.timestamps
    end

    add_index :excess_multipliers, :amount, unique: true
  end
end
