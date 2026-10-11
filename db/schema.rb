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

ActiveRecord::Schema[8.1].define(version: 2026_10_11_040000) do
  create_table "account_invitations", force: :cascade do |t|
    t.datetime "accepted_at"
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.datetime "expires_at", null: false
    t.string "token_digest", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["email_address"], name: "index_account_invitations_on_email_address", unique: true, where: "accepted_at IS NULL"
    t.index ["token_digest"], name: "index_account_invitations_on_token_digest", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "agent_keys", force: :cascade do |t|
    t.text "api_key", null: false
    t.datetime "created_at", null: false
    t.string "ending", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_agent_keys_on_user_id", unique: true
  end

  create_table "arrangements", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.json "files", default: [], null: false
    t.integer "lock_version", default: 0, null: false
    t.json "made", default: [], null: false
    t.string "name", null: false
    t.integer "own_revision"
    t.integer "saved_by_id"
    t.integer "saved_by_revision"
    t.json "score", null: false
    t.json "takes", default: [], null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id", "name"], name: "index_arrangements_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_arrangements_on_user_id"
  end

  create_table "desktop_builds", force: :cascade do |t|
    t.string "arch", null: false
    t.bigint "byte_size", null: false
    t.bigint "bytes_received", default: 0, null: false
    t.string "commit"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.boolean "notarized", default: false, null: false
    t.datetime "published_at"
    t.string "sha256", null: false
    t.datetime "updated_at", null: false
    t.string "version", null: false
    t.index ["sha256"], name: "index_desktop_builds_on_sha256", unique: true
  end

  create_table "every_arrivals", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "kind", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_every_arrivals_on_email_address", unique: true
  end

  create_table "exports", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.bigint "bytes_received", default: 0, null: false
    t.string "content_type", null: false
    t.datetime "created_at", null: false
    t.float "duration", null: false
    t.datetime "kept_at"
    t.float "lufs"
    t.string "made_on"
    t.string "name", null: false
    t.float "peak"
    t.string "piece"
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id", "kept_at", "id"], name: "index_exports_on_user_id_and_kept_at_and_id"
    t.index ["user_id", "uid"], name: "index_exports_on_user_id_and_uid", unique: true
    t.index ["user_id"], name: "index_exports_on_user_id"
  end

  create_table "invite_requests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_invite_requests_on_email_address", unique: true
  end

  create_table "piece_shares", force: :cascade do |t|
    t.integer "arrangement_id", null: false
    t.string "email_address", null: false
    t.datetime "ended_at"
    t.integer "member_id"
    t.datetime "opened_at"
    t.integer "owner_id", null: false
    t.datetime "shared_at", null: false
    t.index ["arrangement_id", "email_address"], name: "index_piece_shares_on_arrangement_id_and_email_address", unique: true
    t.index ["email_address"], name: "index_piece_shares_on_email_address"
    t.index ["member_id"], name: "index_piece_shares_on_member_id"
  end

  create_table "published_pieces", force: :cascade do |t|
    t.bigint "audio_byte_size"
    t.bigint "audio_bytes_received", default: 0, null: false
    t.bigint "byte_size", null: false
    t.bigint "bytes_received", default: 0, null: false
    t.datetime "created_at", null: false
    t.text "description", default: "", null: false
    t.float "duration", null: false
    t.string "kind", default: "audio", null: false
    t.datetime "published_at"
    t.string "slug", null: false
    t.json "tags", default: [], null: false
    t.string "title", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.json "wave", default: [], null: false
    t.index ["published_at", "id"], name: "index_published_pieces_on_published_at_and_id"
    t.index ["slug"], name: "index_published_pieces_on_slug", unique: true
    t.index ["user_id", "uid"], name: "index_published_pieces_on_user_id_and_uid", unique: true
    t.index ["user_id"], name: "index_published_pieces_on_user_id"
  end

  create_table "samples", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_samples_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "sound_files", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id", "uid"], name: "index_sound_files_on_user_id_and_uid", unique: true
    t.index ["user_id"], name: "index_sound_files_on_user_id"
  end

  create_table "soundcloud_connections", force: :cascade do |t|
    t.text "access_token", null: false
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.boolean "needs_reconnect", default: false, null: false
    t.string "permalink_url"
    t.string "redirect_uri", null: false
    t.text "refresh_token", null: false
    t.datetime "updated_at", null: false
    t.string "urn"
    t.integer "user_id", null: false
    t.string "username"
    t.index ["user_id"], name: "index_soundcloud_connections_on_user_id", unique: true
  end

  create_table "soundcloud_uploads", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.bigint "bytes_received", default: 0, null: false
    t.string "content_type", null: false
    t.string "cover_status", default: "none", null: false
    t.datetime "created_at", null: false
    t.text "description", default: "", null: false
    t.float "duration", default: 0.0, null: false
    t.string "error"
    t.string "permalink_url"
    t.string "sharing", default: "private", null: false
    t.string "status", default: "receiving", null: false
    t.json "tags", default: [], null: false
    t.string "title", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.string "urn"
    t.integer "user_id", null: false
    t.string "username"
    t.index ["user_id", "uid"], name: "index_soundcloud_uploads_on_user_id_and_uid", unique: true
    t.index ["user_id"], name: "index_soundcloud_uploads_on_user_id"
  end

  create_table "takes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id", "uid"], name: "index_takes_on_user_id_and_uid", unique: true
    t.index ["user_id"], name: "index_takes_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "name"
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "agent_keys", "users"
  add_foreign_key "arrangements", "users"
  add_foreign_key "exports", "users"
  add_foreign_key "published_pieces", "users"
  add_foreign_key "samples", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "sound_files", "users"
  add_foreign_key "soundcloud_connections", "users"
  add_foreign_key "soundcloud_uploads", "users"
  add_foreign_key "takes", "users"
end
