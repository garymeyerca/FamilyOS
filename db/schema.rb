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

ActiveRecord::Schema[8.1].define(version: 2026_01_20_025001) do
  create_table "checks", force: :cascade do |t|
    t.text "comment"
    t.datetime "created_at", null: false
    t.datetime "done_at", null: false
    t.integer "done_by_id", null: false
    t.date "done_on", null: false
    t.integer "item_id", null: false
    t.datetime "updated_at", null: false
    t.integer "verified_by_id"
    t.index ["done_by_id"], name: "index_checks_on_done_by_id"
    t.index ["item_id", "done_on"], name: "index_checks_on_item_id_and_done_on", unique: true
    t.index ["item_id"], name: "index_checks_on_item_id"
    t.index ["verified_by_id"], name: "index_checks_on_verified_by_id"
  end

  create_table "households", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "invite_code", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["invite_code"], name: "index_households_on_invite_code", unique: true
  end

  create_table "items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "due_on"
    t.integer "estimate_bucket"
    t.integer "list_id", null: false
    t.text "notes"
    t.integer "position", default: 0
    t.boolean "requires_verification", default: false
    t.json "schedule_rule"
    t.integer "status", default: 0
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["list_id", "position"], name: "index_items_on_list_id_and_position"
    t.index ["list_id"], name: "index_items_on_list_id"
  end

  create_table "lists", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "household_id", null: false
    t.integer "kind", default: 0, null: false
    t.integer "owner_id"
    t.string "routine_time"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["household_id", "kind"], name: "index_lists_on_household_id_and_kind"
    t.index ["household_id"], name: "index_lists_on_household_id"
    t.index ["owner_id"], name: "index_lists_on_owner_id"
  end

  create_table "people", force: :cascade do |t|
    t.boolean "active", default: true
    t.string "avatar_color", default: "#B45309"
    t.datetime "created_at", null: false
    t.integer "household_id", null: false
    t.string "name", null: false
    t.string "password_digest"
    t.string "pin_digest"
    t.integer "role", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["household_id", "name"], name: "index_people_on_household_id_and_name", unique: true
    t.index ["household_id"], name: "index_people_on_household_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.string "ip_address"
    t.integer "person_id", null: false
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.index ["person_id"], name: "index_sessions_on_person_id"
    t.index ["token"], name: "index_sessions_on_token", unique: true
  end

  add_foreign_key "checks", "items"
  add_foreign_key "checks", "people", column: "done_by_id"
  add_foreign_key "checks", "people", column: "verified_by_id"
  add_foreign_key "items", "lists"
  add_foreign_key "lists", "households"
  add_foreign_key "lists", "people", column: "owner_id"
  add_foreign_key "people", "households"
  add_foreign_key "sessions", "people"
end
