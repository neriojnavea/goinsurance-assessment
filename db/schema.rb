# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_10_27_010700) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "age_multipliers", force: :cascade do |t|
    t.integer "age", null: false
    t.decimal "multiplier", precision: 10, scale: 4, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["age"], name: "index_age_multipliers_on_age", unique: true
    t.check_constraint "age >= 0 AND age <= 120", name: "valid_age_range"
  end

  create_table "bases", force: :cascade do |t|
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "destinations", force: :cascade do |t|
    t.string "name", null: false
    t.bigint "region_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_destinations_on_name", unique: true
    t.index ["region_id"], name: "index_destinations_on_region_id"
  end

  create_table "duration_multipliers", force: :cascade do |t|
    t.integer "min_days", null: false
    t.integer "max_days", null: false
    t.decimal "multiplier", precision: 10, scale: 4, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["min_days", "max_days"], name: "index_duration_multipliers_on_min_days_and_max_days"
    t.check_constraint "max_days >= min_days", name: "valid_duration_range"
  end

  create_table "excess_multipliers", force: :cascade do |t|
    t.integer "amount", null: false
    t.decimal "multiplier", precision: 10, scale: 4, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["amount"], name: "index_excess_multipliers_on_amount", unique: true
  end

  create_table "level_of_covers", force: :cascade do |t|
    t.string "name", null: false
    t.decimal "multiplier", precision: 10, scale: 4, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_level_of_covers_on_name", unique: true
  end

  create_table "max_trip_lengths", force: :cascade do |t|
    t.integer "days", null: false
    t.decimal "multiplier", precision: 10, scale: 4, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["days"], name: "index_max_trip_lengths_on_days", unique: true
  end

  create_table "quote_destinations", force: :cascade do |t|
    t.bigint "quote_id", null: false
    t.bigint "destination_id", null: false
    t.datetime "created_at", precision: nil, default: -> { "CURRENT_TIMESTAMP" }, null: false
    t.index ["destination_id"], name: "index_quote_destinations_on_destination_id"
    t.index ["quote_id", "destination_id"], name: "index_quote_destinations_on_quote_and_destination", unique: true
    t.index ["quote_id"], name: "index_quote_destinations_on_quote_id"
  end

  create_table "quotes", force: :cascade do |t|
    t.string "uuid", limit: 10, null: false
    t.string "trip_type", limit: 20, null: false
    t.date "start_date", null: false
    t.date "end_date"
    t.bigint "max_trip_length_id"
    t.boolean "cruise_selected", default: false
    t.string "session_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_quotes_on_created_at"
    t.index ["session_id"], name: "index_quotes_on_session_id"
    t.index ["uuid"], name: "index_quotes_on_uuid", unique: true
    t.check_constraint "end_date IS NULL OR end_date >= start_date", name: "check_valid_dates"
    t.check_constraint "trip_type::text = ANY (ARRAY['single_one_way'::character varying::text, 'single_return'::character varying::text, 'annual_multi_trip'::character varying::text])", name: "check_trip_type"
  end

  create_table "regions", force: :cascade do |t|
    t.integer "zone_number", null: false
    t.decimal "destination_multiplier", precision: 10, scale: 4, null: false
    t.decimal "cruise_amount", precision: 10, scale: 2, null: false
    t.decimal "snow_per_day_amount", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["zone_number"], name: "index_regions_on_zone_number", unique: true
  end

  create_table "snow_coverages", force: :cascade do |t|
    t.bigint "quote_id", null: false
    t.date "start_date", null: false
    t.date "end_date", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["quote_id"], name: "index_snow_coverages_on_quote_id"
    t.check_constraint "end_date >= start_date", name: "check_valid_snow_dates"
  end

  create_table "travelers", force: :cascade do |t|
    t.bigint "quote_id", null: false
    t.string "name", null: false
    t.date "date_of_birth", null: false
    t.string "email"
    t.string "mobile", limit: 50
    t.boolean "is_lead", default: false
    t.integer "age_at_quote", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["is_lead"], name: "index_travelers_on_is_lead"
    t.index ["quote_id"], name: "index_travelers_on_quote_id"
    t.check_constraint "age_at_quote >= 0 AND age_at_quote <= 120", name: "check_valid_age"
  end

  create_table "trip_types", force: :cascade do |t|
    t.string "name", null: false
    t.decimal "multiplier", precision: 10, scale: 4, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_trip_types_on_name", unique: true
  end

  add_foreign_key "destinations", "regions"
  add_foreign_key "quote_destinations", "destinations", on_delete: :cascade
  add_foreign_key "quote_destinations", "quotes", on_delete: :cascade
  add_foreign_key "quotes", "max_trip_lengths"
  add_foreign_key "snow_coverages", "quotes", on_delete: :cascade
  add_foreign_key "travelers", "quotes", on_delete: :cascade
end
