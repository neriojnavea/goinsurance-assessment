class CreateAgeMultipliers < ActiveRecord::Migration[8.0]
  def change
    create_table :age_multipliers do |t|
      t.integer :age, null: false
      t.decimal :multiplier, precision: 10, scale: 4, null: false

      t.timestamps
    end

    add_index :age_multipliers, :age, unique: true
    add_check_constraint :age_multipliers, "age >= 0 AND age <= 120", name: "valid_age_range"
  end
end
