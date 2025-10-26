class CreateSnowCoverages < ActiveRecord::Migration[8.0]
  def change
    create_table :snow_coverages do |t|
      t.bigint :quote_id, null: false
      t.date :start_date, null: false
      t.date :end_date, null: false

      t.timestamps
    end

    add_index :snow_coverages, :quote_id

    add_foreign_key :snow_coverages, :quotes, on_delete: :cascade
  end
end
