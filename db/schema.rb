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

ActiveRecord::Schema[8.1].define(version: 2026_06_23_204734) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "experiment_id", null: false
    t.string "kind", null: false
    t.datetime "updated_at", null: false
    t.string "variant", null: false
    t.string "visitor_id", null: false
    t.index ["experiment_id", "variant", "kind"], name: "index_events_on_experiment_id_and_variant_and_kind"
    t.index ["experiment_id", "visitor_id", "kind"], name: "index_events_unique_visitor_kind", unique: true
    t.index ["experiment_id"], name: "index_events_on_experiment_id"
  end

  create_table "experiments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "hypothesis"
    t.string "name", null: false
    t.string "primary_metric", default: "conversion"
    t.string "status", default: "draft", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "events", "experiments"
end
