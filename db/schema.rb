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

ActiveRecord::Schema[8.1].define(version: 2026_12_27_120000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "cnae_codes", force: :cascade do |t|
    t.string "code"
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "companies", force: :cascade do |t|
    t.string "cnpj_root", limit: 8, null: false
    t.string "corporate_name", null: false
    t.bigint "legal_nature_id", null: false
    t.bigint "responsible_qualification_id", null: false
    t.decimal "share_capital", precision: 17, scale: 2, default: "0.0", null: false
    t.string "company_size", limit: 2, null: false
    t.string "federative_entity"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cnpj_root"], name: "index_companies_on_cnpj_root", unique: true
    t.index ["legal_nature_id"], name: "index_companies_on_legal_nature_id"
    t.index ["responsible_qualification_id"], name: "index_companies_on_responsible_qualification_id"
  end

  create_table "countries", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_countries_on_code", unique: true
  end

  create_table "demo_requests", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "company", null: false
    t.string "segment", null: false
    t.string "intent", default: "demo", null: false
    t.string "locale", default: "pt-BR", null: false
    t.text "message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_demo_requests_on_created_at"
  end

  create_table "identities", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "provider", null: false
    t.string "uid", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["provider", "uid"], name: "index_identities_on_provider_and_uid", unique: true
    t.index ["user_id"], name: "index_identities_on_user_id"
  end

  create_table "legal_natures", force: :cascade do |t|
    t.string "code"
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "partners", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "partner_type", limit: 1, null: false
    t.string "name", null: false
    t.string "document_number"
    t.bigint "qualification_id", null: false
    t.date "joined_at", null: false
    t.bigint "country_id"
    t.string "legal_representative_document"
    t.string "legal_representative_name"
    t.bigint "legal_representative_qualification_id"
    t.string "age_range", limit: 1
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_partners_on_company_id"
    t.index ["country_id"], name: "index_partners_on_country_id"
    t.index ["legal_representative_qualification_id"], name: "index_partners_on_legal_representative_qualification_id"
    t.index ["qualification_id"], name: "index_partners_on_qualification_id"
  end

  create_table "plans", force: :cascade do |t|
    t.string "modality", null: false
    t.string "period", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "price", precision: 10, scale: 2, default: "0.0", null: false
    t.jsonb "inclusions", default: [], null: false
    t.index ["modality", "period"], name: "index_plans_on_modality_and_period", unique: true
  end

  create_table "qualifications", force: :cascade do |t|
    t.string "code"
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "registration_status_reasons", force: :cascade do |t|
    t.string "code"
    t.string "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "admin", default: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "companies", "legal_natures"
  add_foreign_key "companies", "qualifications", column: "responsible_qualification_id"
  add_foreign_key "identities", "users"
  add_foreign_key "partners", "companies"
  add_foreign_key "partners", "countries"
  add_foreign_key "partners", "qualifications"
  add_foreign_key "partners", "qualifications", column: "legal_representative_qualification_id"
end
