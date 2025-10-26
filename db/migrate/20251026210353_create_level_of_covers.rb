class CreateLevelOfCovers < ActiveRecord::Migration[8.0]
  def change
    create_table :level_of_covers do |t|
      t.string :name, null: false
      t.decimal :multiplier, precision: 10, scale: 4, null: false

      t.timestamps
    end

    add_index :level_of_covers, :name, unique: true
  end
end
