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

ActiveRecord::Schema[8.1].define(version: 2025_11_25_093921) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "comments", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.integer "downvote_count"
    t.boolean "is_deleted"
    t.bigint "parent_id"
    t.bigint "ripple_id", null: false
    t.datetime "updated_at", null: false
    t.integer "upvote_count"
    t.bigint "user_id", null: false
    t.index ["parent_id"], name: "index_comments_on_parent_id"
    t.index ["ripple_id"], name: "index_comments_on_ripple_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "message"
    t.json "metadata"
    t.string "notification_type"
    t.boolean "read", default: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "password_reset_tokens", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.boolean "used", default: false, null: false
    t.bigint "user_id", null: false
    t.index ["expires_at"], name: "index_password_reset_tokens_on_expires_at"
    t.index ["token"], name: "index_password_reset_tokens_on_token", unique: true
    t.index ["user_id"], name: "index_password_reset_tokens_on_user_id"
  end

  create_table "ponds", force: :cascade do |t|
    t.string "category"
    t.datetime "created_at", null: false
    t.bigint "created_by_user_id"
    t.text "description"
    t.integer "member_count"
    t.string "name"
    t.text "rules"
    t.datetime "updated_at", null: false
    t.index ["created_by_user_id"], name: "index_ponds_on_created_by_user_id"
    t.index ["member_count"], name: "index_ponds_on_member_count"
    t.index ["name"], name: "index_ponds_on_name", unique: true
  end

  create_table "reports", force: :cascade do |t|
    t.text "admin_notes"
    t.text "content_snapshot"
    t.datetime "created_at", null: false
    t.text "details"
    t.bigint "pond_id"
    t.string "reason"
    t.text "reported_content_snapshot"
    t.bigint "reported_id", null: false
    t.string "reported_type", null: false
    t.bigint "reporter_id", null: false
    t.string "reporter_type", null: false
    t.text "resolution_notes"
    t.datetime "resolved_at"
    t.bigint "resolved_by_id"
    t.string "status", default: "pending"
    t.datetime "updated_at", null: false
    t.index ["pond_id"], name: "index_reports_on_pond_id"
    t.index ["reported_type", "reported_id"], name: "index_reports_on_reported"
    t.index ["reporter_type", "reporter_id"], name: "index_reports_on_reporter"
    t.index ["resolved_by_id"], name: "index_reports_on_resolved_by_id"
  end

  create_table "ripples", force: :cascade do |t|
    t.integer "comments_count"
    t.text "content"
    t.datetime "created_at", null: false
    t.integer "downvote_count"
    t.boolean "is_locked"
    t.boolean "is_pinned"
    t.bigint "pond_id", null: false
    t.string "summary"
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "upvote_count"
    t.bigint "user_id", null: false
    t.integer "view_count"
    t.index ["pond_id"], name: "index_ripples_on_pond_id"
    t.index ["user_id"], name: "index_ripples_on_user_id"
  end

  create_table "user_ponds", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "is_banned"
    t.boolean "is_moderator", default: false, null: false
    t.datetime "joined_at"
    t.bigint "pond_id", null: false
    t.string "role"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["pond_id", "is_moderator"], name: "index_user_ponds_on_pond_id_and_is_moderator"
    t.index ["pond_id"], name: "index_user_ponds_on_pond_id"
    t.index ["user_id"], name: "index_user_ponds_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.text "bio"
    t.date "cake_day"
    t.integer "comment_karma"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.boolean "is_admin", default: false, null: false
    t.integer "post_karma"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.string "username"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  create_table "views", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "ripple_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["ripple_id"], name: "index_views_on_ripple_id"
    t.index ["user_id", "ripple_id"], name: "index_views_on_user_id_and_ripple_id", unique: true
    t.index ["user_id"], name: "index_views_on_user_id"
  end

  create_table "votes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.integer "vote_type"
    t.bigint "voteable_id", null: false
    t.string "voteable_type", null: false
    t.index ["user_id"], name: "index_votes_on_user_id"
    t.index ["voteable_type", "voteable_id"], name: "index_votes_on_voteable"
  end

  add_foreign_key "comments", "comments", column: "parent_id"
  add_foreign_key "comments", "ripples"
  add_foreign_key "comments", "users"
  add_foreign_key "notifications", "users"
  add_foreign_key "password_reset_tokens", "users"
  add_foreign_key "ponds", "users", column: "created_by_user_id"
  add_foreign_key "reports", "ponds"
  add_foreign_key "reports", "users", column: "resolved_by_id"
  add_foreign_key "ripples", "ponds"
  add_foreign_key "ripples", "users"
  add_foreign_key "user_ponds", "ponds"
  add_foreign_key "user_ponds", "users"
  add_foreign_key "views", "ripples"
  add_foreign_key "views", "users"
  add_foreign_key "votes", "users"
end
