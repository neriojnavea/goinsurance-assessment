class CreateDurationMultipliers < ActiveRecord::Migration[8.0]
  def change
    create_table :duration_multipliers do |t|
      t.integer :min_days, null: false
      t.integer :max_days, null: false
      t.decimal :multiplier, precision: 10, scale: 4, null: false

      t.timestamps
    end

    add_index :duration_multipliers, [:min_days, :max_days]
    add_check_constraint :duration_multipliers, "max_days >= min_days", name: "valid_duration_range"
  end
end
