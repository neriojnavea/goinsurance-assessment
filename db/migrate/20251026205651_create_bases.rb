class CreateBases < ActiveRecord::Migration[8.0]
  def change
    create_table :bases do |t|
      t.decimal :amount, precision: 10, scale: 2, null: false

      t.timestamps
    end
  end
end
