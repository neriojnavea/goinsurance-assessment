class CreateDestinations < ActiveRecord::Migration[8.0]
  def change
    create_table :destinations do |t|
      t.string :name, null: false
      t.bigint :region_id, null: false

      t.timestamps
    end

    add_index :destinations, :name, unique: true
    add_index :destinations, :region_id
    add_foreign_key :destinations, :regions
  end
end
