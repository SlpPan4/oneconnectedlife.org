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

ActiveRecord::Schema[8.1].define(version: 2026_04_08_093035) do
  create_table "action_game_profiles", force: :cascade do |t|
    t.integer "alerts_volume", default: 70, null: false
    t.boolean "allow_late_commit", default: false, null: false
    t.integer "commit_length", default: 1, null: false
    t.datetime "created_at", null: false
    t.string "integrity_level", default: "practitioner", null: false
    t.integer "tick_volume", default: 20, null: false
    t.integer "ticking_frequency", default: 1, null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_action_game_profiles_on_user_id", unique: true
  end

  create_table "action_teams", force: :cascade do |t|
    t.string "color", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id", "name"], name: "index_action_teams_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_action_teams_on_user_id"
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

  create_table "aktions", force: :cascade do |t|
    t.integer "action_team_id"
    t.json "break_activities"
    t.boolean "choice_confirmed", default: false, null: false
    t.boolean "completed", default: false, null: false
    t.datetime "created_at", null: false
    t.text "flow_notes"
    t.integer "flow_score"
    t.string "focus"
    t.string "google_event_id"
    t.datetime "timeslot", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.text "value_notes"
    t.integer "value_score"
    t.integer "verb_id"
    t.index ["action_team_id"], name: "index_aktions_on_action_team_id"
    t.index ["user_id", "timeslot"], name: "index_aktions_on_user_id_and_timeslot", unique: true
    t.index ["user_id"], name: "index_aktions_on_user_id"
    t.index ["verb_id"], name: "index_aktions_on_verb_id"
  end

  create_table "attendances", force: :cascade do |t|
    t.boolean "attended", default: false
    t.datetime "created_at", null: false
    t.integer "event_session_id", null: false
    t.integer "participant_id", null: false
    t.string "rsvp", default: "yes"
    t.string "source"
    t.datetime "updated_at", null: false
    t.index ["event_session_id"], name: "index_attendances_on_event_session_id"
    t.index ["participant_id", "event_session_id"], name: "index_attendances_on_participant_id_and_event_session_id", unique: true
    t.index ["participant_id"], name: "index_attendances_on_participant_id"
  end

  create_table "challenge_enrollments", force: :cascade do |t|
    t.datetime "accepted_at", null: false
    t.integer "challenge_id", null: false
    t.datetime "created_at", null: false
    t.datetime "ends_at", null: false
    t.json "progress_data"
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["challenge_id"], name: "index_challenge_enrollments_on_challenge_id"
    t.index ["user_id", "challenge_id", "status"], name: "idx_enrollments_user_challenge_status"
    t.index ["user_id"], name: "index_challenge_enrollments_on_user_id"
  end

  create_table "challenges", force: :cascade do |t|
    t.boolean "available", default: true, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "duration_days", null: false
    t.string "name", null: false
    t.boolean "recurring", default: false, null: false
    t.text "reward_text"
    t.integer "success_threshold"
    t.integer "target_count", null: false
    t.datetime "updated_at", null: false
    t.string "verification_key", null: false
    t.index ["verification_key"], name: "index_challenges_on_verification_key", unique: true
  end

  create_table "comments", force: :cascade do |t|
    t.bigint "commentable_id", null: false
    t.string "commentable_type", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["commentable_type", "commentable_id"], name: "index_comments_on_commentable_type_and_commentable_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "connection_games", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.text "aliases"
    t.string "coda_row_id"
    t.string "complexity"
    t.string "connection_level"
    t.datetime "created_at", null: false
    t.text "description"
    t.string "domain"
    t.integer "group_size_max"
    t.integer "group_size_min"
    t.text "haiku"
    t.string "importance"
    t.string "intensity"
    t.string "name", null: false
    t.boolean "online", default: false, null: false
    t.integer "position"
    t.text "rules"
    t.string "stewards"
    t.datetime "updated_at", null: false
    t.text "why_we_play"
    t.boolean "wild_card", default: false, null: false
    t.index ["name"], name: "index_connection_games_on_name", unique: true
  end

  create_table "customer_relationships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "customer_id", null: false
    t.string "initiated_by", null: false
    t.integer "missed_confirmations", default: 0, null: false
    t.integer "performer_id", null: false
    t.datetime "probation_at"
    t.string "status", default: "pending", null: false
    t.datetime "suspended_at"
    t.datetime "updated_at", null: false
    t.index ["customer_id", "performer_id"], name: "index_customer_relationships_on_customer_id_and_performer_id", unique: true
    t.index ["customer_id"], name: "index_customer_relationships_on_customer_id"
    t.index ["performer_id"], name: "index_customer_relationships_on_performer_id"
  end

  create_table "event_sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "ends_at"
    t.integer "event_id", null: false
    t.string "hipsy_event_id"
    t.string "location"
    t.datetime "starts_at", null: false
    t.string "status", default: "scheduled"
    t.string "ticket_tailor_event_id"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_event_sessions_on_event_id"
  end

  create_table "events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "event_type", default: "standalone"
    t.string "hipsy_event_slug"
    t.string "image_url"
    t.string "location"
    t.string "module_key", default: "connection_games", null: false
    t.string "status", default: "draft"
    t.string "ticket_tailor_series_id"
    t.string "timezone"
    t.string "title", null: false
    t.datetime "updated_at", null: false
  end

  create_table "friends_reflections", force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "week_number"
    t.index ["user_id"], name: "index_friends_reflections_on_user_id"
  end

  create_table "friendships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "friend_name", null: false
    t.string "friend_phone", null: false
    t.datetime "last_check_in_at"
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_friendships_on_user_id"
  end

  create_table "game_plays", force: :cascade do |t|
    t.integer "connection_game_id", null: false
    t.datetime "created_at", null: false
    t.integer "event_session_id"
    t.integer "participant_id", null: false
    t.datetime "updated_at", null: false
    t.index ["connection_game_id"], name: "index_game_plays_on_connection_game_id"
    t.index ["event_session_id"], name: "index_game_plays_on_event_session_id"
    t.index ["participant_id", "connection_game_id", "event_session_id"], name: "index_game_plays_uniqueness", unique: true
    t.index ["participant_id"], name: "index_game_plays_on_participant_id"
  end

  create_table "google_calendar_connections", force: :cascade do |t|
    t.text "access_token"
    t.text "broken_reason"
    t.datetime "created_at", null: false
    t.string "google_calendar_id"
    t.string "google_email"
    t.datetime "last_synced_at"
    t.text "refresh_token"
    t.string "scopes"
    t.boolean "sync_enabled", default: true, null: false
    t.string "sync_status", default: "active", null: false
    t.datetime "token_expires_at"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_google_calendar_connections_on_user_id", unique: true
  end

  create_table "invitations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.datetime "expires_at", null: false
    t.integer "inviter_id", null: false
    t.string "name", null: false
    t.string "status", default: "pending", null: false
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.index ["inviter_id", "email"], name: "index_invitations_on_inviter_id_and_email"
    t.index ["inviter_id"], name: "index_invitations_on_inviter_id"
    t.index ["token"], name: "index_invitations_on_token", unique: true
  end

  create_table "life_updates", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "published_at"
    t.string "status", default: "draft"
    t.string "title"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "video_id"
    t.string "video_url"
    t.index ["user_id"], name: "index_life_updates_on_user_id"
    t.index ["video_id"], name: "index_life_updates_on_video_id"
  end

  create_table "missing_manual_entries", force: :cascade do |t|
    t.text "answer"
    t.json "contexts", default: []
    t.datetime "created_at", null: false
    t.integer "importance"
    t.integer "missing_manual_question_id", null: false
    t.integer "privacy", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["missing_manual_question_id"], name: "index_missing_manual_entries_on_missing_manual_question_id"
    t.index ["user_id", "missing_manual_question_id"], name: "index_mm_entries_on_user_and_question", unique: true
    t.index ["user_id"], name: "index_missing_manual_entries_on_user_id"
  end

  create_table "missing_manual_profiles", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "manual_title_style", default: 0, null: false
    t.integer "questions_per_page", default: 1, null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_missing_manual_profiles_on_user_id", unique: true
  end

  create_table "missing_manual_questions", force: :cascade do |t|
    t.string "category", null: false
    t.datetime "created_at", null: false
    t.integer "creator_id"
    t.json "default_contexts", default: []
    t.integer "default_importance", default: 3, null: false
    t.integer "position", default: 0, null: false
    t.text "text", null: false
    t.datetime "updated_at", null: false
    t.integer "visibility", default: 0, null: false
    t.index ["category", "position"], name: "index_missing_manual_questions_on_category_and_position"
    t.index ["creator_id"], name: "index_missing_manual_questions_on_creator_id"
    t.index ["visibility"], name: "index_missing_manual_questions_on_visibility"
  end

  create_table "missing_manual_shares", force: :cascade do |t|
    t.string "context", null: false
    t.datetime "created_at", null: false
    t.integer "owner_id", null: false
    t.integer "recipient_id", null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id", "recipient_id", "context"], name: "index_mm_shares_on_owner_recipient_context", unique: true
    t.index ["owner_id"], name: "index_missing_manual_shares_on_owner_id"
    t.index ["recipient_id"], name: "index_missing_manual_shares_on_recipient_id"
  end

  create_table "module_registrations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "enabled_at", null: false
    t.string "module_key", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.boolean "visible", default: true, null: false
    t.index ["user_id", "module_key"], name: "index_module_registrations_on_user_id_and_module_key", unique: true
    t.index ["user_id"], name: "index_module_registrations_on_user_id"
  end

  create_table "module_settings", force: :cascade do |t|
    t.string "access_type"
    t.string "color"
    t.datetime "created_at", null: false
    t.string "description"
    t.string "module_key"
    t.string "name"
    t.datetime "updated_at", null: false
    t.string "visibility"
    t.index ["module_key"], name: "index_module_settings_on_module_key", unique: true
  end

  create_table "notifications", force: :cascade do |t|
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.string "notification_type", null: false
    t.integer "promise_id"
    t.datetime "read_at"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["promise_id"], name: "index_notifications_on_promise_id"
    t.index ["user_id", "created_at"], name: "index_notifications_on_user_id_and_created_at"
    t.index ["user_id", "read_at"], name: "index_notifications_on_user_id_and_read_at"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "participants", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "hipsy_order_id"
    t.string "name", null: false
    t.string "phone"
    t.string "status", default: "drop_in", null: false
    t.string "ticket_tailor_order_id"
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.text "working_on"
    t.index ["email"], name: "index_participants_on_email"
    t.index ["name"], name: "index_participants_on_name", unique: true
    t.index ["user_id"], name: "index_participants_on_user_id"
  end

  create_table "phone_verifications", force: :cascade do |t|
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.string "phone_number", null: false
    t.datetime "sent_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.datetime "verified_at"
    t.index ["user_id", "phone_number"], name: "index_phone_verifications_on_user_id_and_phone_number"
    t.index ["user_id"], name: "index_phone_verifications_on_user_id"
  end

  create_table "poems", force: :cascade do |t|
    t.string "collection_name"
    t.datetime "created_at", null: false
    t.date "date_written"
    t.text "epigraph"
    t.string "epigraph_attribution"
    t.text "featured_lines"
    t.text "full_text", null: false
    t.string "location"
    t.integer "number"
    t.string "poem_type", null: false
    t.string "poet_name"
    t.integer "position"
    t.string "rhyme_and_meter"
    t.string "slug", null: false
    t.json "tags", default: []
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.integer "year_written"
    t.index ["number"], name: "index_poems_on_number", unique: true, where: "number IS NOT NULL"
    t.index ["poem_type"], name: "index_poems_on_poem_type"
    t.index ["poet_name"], name: "index_poems_on_poet_name"
    t.index ["slug"], name: "index_poems_on_slug", unique: true
  end

  create_table "profile_widgets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "enabled", default: true, null: false
    t.integer "position"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.string "widget_key"
    t.index ["user_id", "widget_key"], name: "index_profile_widgets_on_user_id_and_widget_key", unique: true
    t.index ["user_id"], name: "index_profile_widgets_on_user_id"
  end

  create_table "promise_versions", force: :cascade do |t|
    t.string "action", null: false
    t.integer "actor_id", null: false
    t.text "conditions_of_satisfaction"
    t.datetime "created_at", null: false
    t.datetime "deadline"
    t.text "note"
    t.integer "promise_id", null: false
    t.text "so_that"
    t.string "title"
    t.integer "version_number", null: false
    t.index ["actor_id"], name: "index_promise_versions_on_actor_id"
    t.index ["promise_id", "version_number"], name: "index_promise_versions_on_promise_id_and_version_number", unique: true
    t.index ["promise_id"], name: "index_promise_versions_on_promise_id"
  end

  create_table "promises", force: :cascade do |t|
    t.integer "cancel_proposed_by"
    t.text "conditions_of_satisfaction", null: false
    t.text "confirmation_note"
    t.datetime "created_at", null: false
    t.integer "customer_id", null: false
    t.datetime "deadline", null: false
    t.datetime "deadline_reminded_at"
    t.text "decline_note"
    t.text "fulfillment_note"
    t.text "learning"
    t.integer "performer_id", null: false
    t.string "promise_type", default: "self", null: false
    t.text "reflection"
    t.integer "renegotiation_proposed_by"
    t.text "so_that", null: false
    t.string "status", default: "acceptance_pending", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.integer "version_number", default: 1, null: false
    t.index ["customer_id", "status"], name: "index_promises_on_customer_id_and_status"
    t.index ["customer_id"], name: "index_promises_on_customer_id"
    t.index ["performer_id", "status"], name: "index_promises_on_performer_id_and_status"
    t.index ["performer_id"], name: "index_promises_on_performer_id"
    t.index ["status", "deadline"], name: "index_promises_on_status_and_deadline"
  end

  create_table "reflections", force: :cascade do |t|
    t.string "author_type", default: "participant", null: false
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.integer "event_session_id"
    t.integer "participant_id"
    t.integer "reflectable_id"
    t.string "reflectable_type"
    t.datetime "submitted_at"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["event_session_id"], name: "index_reflections_on_event_session_id"
    t.index ["participant_id"], name: "index_reflections_on_participant_id"
    t.index ["reflectable_type", "reflectable_id"], name: "index_reflections_on_reflectable"
    t.index ["user_id"], name: "index_reflections_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "training_lessons", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.boolean "free", default: false, null: false
    t.integer "position", default: 0, null: false
    t.boolean "published", default: false, null: false
    t.string "slug"
    t.string "title"
    t.datetime "updated_at", null: false
    t.string "video_url"
    t.index ["slug"], name: "index_training_lessons_on_slug", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.boolean "admin", default: false, null: false
    t.datetime "banned_at"
    t.boolean "bot", default: false, null: false
    t.boolean "coach_approved", default: false, null: false
    t.integer "coach_id"
    t.datetime "coach_requested_at"
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.integer "end_of_day_hour", default: 18, null: false
    t.integer "estimated_promise_keeping_rate"
    t.string "handle"
    t.string "name", null: false
    t.boolean "onboarding_completed", default: false, null: false
    t.string "onboarding_phase"
    t.string "password_digest"
    t.string "phone_number"
    t.text "promise_definition"
    t.string "provider"
    t.integer "satisfaction_target", default: 85, null: false
    t.string "time_format", null: false
    t.string "timezone", default: "UTC", null: false
    t.string "uid"
    t.datetime "updated_at", null: false
    t.index ["coach_id"], name: "index_users_on_coach_id"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["handle"], name: "index_users_on_handle", unique: true
    t.index ["provider", "uid"], name: "index_users_on_provider_and_uid", unique: true
  end

  create_table "verbs", force: :cascade do |t|
    t.integer "action_team_id"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "parent_id"
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["action_team_id"], name: "index_verbs_on_action_team_id"
    t.index ["name", "parent_id"], name: "index_verbs_on_name_and_parent_id", unique: true
    t.index ["parent_id"], name: "index_verbs_on_parent_id"
    t.index ["user_id"], name: "index_verbs_on_user_id"
  end

  create_table "video_modules", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "module_key", null: false
    t.datetime "updated_at", null: false
    t.integer "video_id", null: false
    t.index ["video_id", "module_key"], name: "index_video_modules_on_video_id_and_module_key", unique: true
    t.index ["video_id"], name: "index_video_modules_on_video_id"
  end

  create_table "video_participants", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "participant_id", null: false
    t.string "role", default: "participant", null: false
    t.datetime "updated_at", null: false
    t.integer "video_id", null: false
    t.index ["participant_id"], name: "index_video_participants_on_participant_id"
    t.index ["video_id", "participant_id"], name: "index_video_participants_on_video_id_and_participant_id", unique: true
    t.index ["video_id"], name: "index_video_participants_on_video_id"
  end

  create_table "videos", force: :cascade do |t|
    t.text "chapters"
    t.text "chat_transcript"
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "duration_seconds"
    t.datetime "published_at"
    t.date "recorded_on"
    t.string "status", default: "draft"
    t.text "summary"
    t.string "title", null: false
    t.string "tldr"
    t.text "transcript"
    t.datetime "updated_at", null: false
    t.integer "uploader_id"
    t.string "youtube_id", null: false
    t.string "zoom_meeting_id"
    t.index ["recorded_on"], name: "index_videos_on_recorded_on"
    t.index ["uploader_id"], name: "index_videos_on_uploader_id"
    t.index ["youtube_id"], name: "index_videos_on_youtube_id", unique: true
  end

  create_table "welcome_check_ins", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "responded_at"
    t.integer "score"
    t.datetime "sent_at", null: false
    t.string "strategy_shown"
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.boolean "welcomed", default: false, null: false
    t.datetime "welcomed_at"
    t.index ["token"], name: "index_welcome_check_ins_on_token", unique: true
    t.index ["user_id", "sent_at"], name: "index_welcome_check_ins_on_user_id_and_sent_at"
    t.index ["user_id"], name: "index_welcome_check_ins_on_user_id"
  end

  create_table "welcome_partnerships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "partner_id", null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["partner_id"], name: "index_welcome_partnerships_on_partner_id"
    t.index ["user_id"], name: "index_welcome_partnerships_on_user_id"
  end

  create_table "welcome_profiles", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.integer "check_ins_per_day", default: 3, null: false
    t.datetime "created_at", null: false
    t.string "quiet_end", default: "08:00"
    t.string "quiet_start", default: "22:00"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_welcome_profiles_on_user_id", unique: true
  end

  create_table "welcome_resources", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.string "kind", null: false
    t.integer "position"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.string "url"
    t.integer "user_id", null: false
    t.index ["user_id"], name: "index_welcome_resources_on_user_id"
  end

  create_table "welcome_strategies", force: :cascade do |t|
    t.string "category", null: false
    t.datetime "created_at", null: false
    t.string "custom_text"
    t.integer "position", default: 0, null: false
    t.string "strategy_key", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["user_id", "strategy_key"], name: "index_welcome_strategies_on_user_id_and_strategy_key", unique: true
    t.index ["user_id"], name: "index_welcome_strategies_on_user_id"
  end

  create_table "welcome_team_memberships", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "role", default: "member", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.integer "welcome_team_id", null: false
    t.index ["user_id"], name: "index_welcome_team_memberships_on_user_id"
    t.index ["welcome_team_id", "user_id"], name: "index_welcome_team_memberships_on_welcome_team_id_and_user_id", unique: true
    t.index ["welcome_team_id"], name: "index_welcome_team_memberships_on_welcome_team_id"
  end

  create_table "welcome_teams", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "max_size", default: 2, null: false
    t.string "name", null: false
    t.string "status", default: "active", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "action_game_profiles", "users"
  add_foreign_key "action_teams", "users"
  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "aktions", "action_teams"
  add_foreign_key "aktions", "users"
  add_foreign_key "aktions", "verbs"
  add_foreign_key "attendances", "event_sessions"
  add_foreign_key "attendances", "participants"
  add_foreign_key "challenge_enrollments", "challenges"
  add_foreign_key "challenge_enrollments", "users"
  add_foreign_key "comments", "users"
  add_foreign_key "customer_relationships", "users", column: "customer_id"
  add_foreign_key "customer_relationships", "users", column: "performer_id"
  add_foreign_key "event_sessions", "events"
  add_foreign_key "friends_reflections", "users"
  add_foreign_key "friendships", "users"
  add_foreign_key "game_plays", "connection_games"
  add_foreign_key "game_plays", "event_sessions"
  add_foreign_key "game_plays", "participants"
  add_foreign_key "google_calendar_connections", "users"
  add_foreign_key "invitations", "users", column: "inviter_id"
  add_foreign_key "life_updates", "users"
  add_foreign_key "life_updates", "videos"
  add_foreign_key "missing_manual_entries", "missing_manual_questions"
  add_foreign_key "missing_manual_entries", "users"
  add_foreign_key "missing_manual_profiles", "users"
  add_foreign_key "missing_manual_questions", "users", column: "creator_id"
  add_foreign_key "missing_manual_shares", "users", column: "owner_id"
  add_foreign_key "missing_manual_shares", "users", column: "recipient_id"
  add_foreign_key "module_registrations", "users"
  add_foreign_key "notifications", "promises"
  add_foreign_key "notifications", "users"
  add_foreign_key "participants", "users"
  add_foreign_key "phone_verifications", "users"
  add_foreign_key "profile_widgets", "users"
  add_foreign_key "promise_versions", "promises"
  add_foreign_key "promise_versions", "users", column: "actor_id"
  add_foreign_key "promises", "users", column: "customer_id"
  add_foreign_key "promises", "users", column: "performer_id"
  add_foreign_key "reflections", "event_sessions"
  add_foreign_key "reflections", "participants"
  add_foreign_key "reflections", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "users", "users", column: "coach_id"
  add_foreign_key "verbs", "action_teams"
  add_foreign_key "verbs", "users"
  add_foreign_key "verbs", "verbs", column: "parent_id"
  add_foreign_key "video_modules", "videos"
  add_foreign_key "video_participants", "participants"
  add_foreign_key "video_participants", "videos"
  add_foreign_key "videos", "users", column: "uploader_id"
  add_foreign_key "welcome_check_ins", "users"
  add_foreign_key "welcome_partnerships", "users"
  add_foreign_key "welcome_partnerships", "users", column: "partner_id"
  add_foreign_key "welcome_profiles", "users"
  add_foreign_key "welcome_resources", "users"
  add_foreign_key "welcome_strategies", "users"
  add_foreign_key "welcome_team_memberships", "users"
  add_foreign_key "welcome_team_memberships", "welcome_teams"
end
