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

ActiveRecord::Schema[8.0].define(version: 4) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "absence_requests", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.date "start_date", null: false
    t.date "end_date", null: false
    t.text "reason"
    t.string "status", default: "pending"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["start_date"], name: "index_absence_requests_on_start_date"
    t.index ["status"], name: "index_absence_requests_on_status"
    t.index ["user_id"], name: "index_absence_requests_on_user_id"
  end

  create_table "feedbacks", force: :cascade do |t|
    t.text "content", null: false
    t.bigint "author_id", null: false
    t.bigint "employee_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author_id"], name: "index_feedbacks_on_author_id"
    t.index ["created_at"], name: "index_feedbacks_on_created_at"
    t.index ["employee_id"], name: "index_feedbacks_on_employee_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "department"
    t.string "position"
    t.string "phone"
    t.text "address"
    t.decimal "salary", precision: 10, scale: 2
    t.date "hire_date"
    t.bigint "manager_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "type"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["manager_id"], name: "index_users_on_manager_id"
    t.index ["type"], name: "index_users_on_type"
  end

  add_foreign_key "absence_requests", "users"
  add_foreign_key "feedbacks", "users", column: "author_id"
  add_foreign_key "feedbacks", "users", column: "employee_id"
  add_foreign_key "users", "users", column: "manager_id"
end
