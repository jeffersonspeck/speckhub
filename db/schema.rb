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

ActiveRecord::Schema[8.1].define(version: 2026_12_18_220000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "about_contents", force: :cascade do |t|
    t.string "locale", null: false
    t.string "title", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["locale"], name: "index_about_contents_on_locale", unique: true
  end

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "certificate_elements", force: :cascade do |t|
    t.string "code", null: false
    t.string "name", null: false
    t.text "description"
    t.boolean "active", default: true
    t.boolean "is_textual", default: true
    t.text "example_text"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "certificate_templates", force: :cascade do |t|
    t.bigint "company_id"
    t.bigint "user_id"
    t.string "name", null: false
    t.text "description"
    t.string "background_image"
    t.boolean "is_public", default: false
    t.integer "created_by", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "layout_structure", default: {}
    t.index ["company_id"], name: "index_certificate_templates_on_company_id"
    t.index ["user_id"], name: "index_certificate_templates_on_user_id"
  end

  create_table "certificates", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.bigint "certificate_template_id", null: false
    t.datetime "issued_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name"
    t.string "certificate_subtitle"
    t.string "certificate_description"
    t.string "custom_message"
    t.index ["certificate_template_id"], name: "index_certificates_on_certificate_template_id"
    t.index ["event_id"], name: "index_certificates_on_event_id"
  end

  create_table "ckeditor_assets", force: :cascade do |t|
    t.string "data_file_name", null: false
    t.string "data_content_type"
    t.integer "data_file_size"
    t.string "type", limit: 30
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["type"], name: "index_ckeditor_assets_on_type"
  end

  create_table "companies", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "phone"
    t.string "address"
    t.string "city"
    t.string "city_code"
    t.string "zip_code"
    t.string "province"
    t.string "country"
    t.string "website"
    t.integer "created_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "address_number"
    t.string "address_obs"
    t.string "neighborhood"
    t.string "logo"
    t.string "document"
    t.string "document_type"
    t.boolean "active", default: true, null: false
    t.boolean "show_members", default: true, null: false
    t.string "slug", null: false
    t.integer "views_count", default: 0, null: false
    t.index ["slug"], name: "index_companies_on_slug", unique: true
  end

  create_table "company_relationships", force: :cascade do |t|
    t.bigint "parent_company_id", null: false
    t.bigint "child_company_id", null: false
    t.bigint "requester_company_id", null: false
    t.string "status", default: "pending", null: false
    t.datetime "responded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["child_company_id"], name: "index_company_relationships_on_child_company_id"
    t.index ["parent_company_id", "child_company_id"], name: "index_company_relationships_on_parent_and_child", unique: true
    t.index ["parent_company_id"], name: "index_company_relationships_on_parent_company_id"
    t.index ["requester_company_id"], name: "index_company_relationships_on_requester_company_id"
    t.check_constraint "parent_company_id <> child_company_id", name: "company_relationships_different_companies"
  end

  create_table "company_role_permissions", force: :cascade do |t|
    t.bigint "company_role_id", null: false
    t.string "routine", null: false
    t.boolean "can_view", default: false, null: false
    t.boolean "can_list", default: false, null: false
    t.boolean "can_edit", default: false, null: false
    t.boolean "can_delete", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_role_id", "routine"], name: "index_company_role_permissions_on_company_role_id_and_routine", unique: true
    t.index ["company_role_id"], name: "index_company_role_permissions_on_company_role_id"
  end

  create_table "company_roles", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "name", null: false
    t.boolean "active", default: true, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "requestable", default: true, null: false
    t.boolean "system_role", default: false, null: false
    t.index ["company_id", "name"], name: "index_company_roles_on_company_id_and_name", unique: true
    t.index ["company_id"], name: "index_company_roles_on_company_id"
  end

  create_table "company_users", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "company_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "company_role_id", null: false
    t.string "status", default: "pending", null: false
    t.string "initiated_by", default: "institution", null: false
    t.bigint "requested_by_id"
    t.datetime "responded_at"
    t.boolean "requests_ownership", default: false, null: false
    t.index ["company_id", "status"], name: "index_company_users_on_company_id_and_status"
    t.index ["company_id"], name: "index_company_users_on_company_id"
    t.index ["company_role_id"], name: "index_company_users_on_company_role_id"
    t.index ["requested_by_id"], name: "index_company_users_on_requested_by_id"
    t.index ["user_id", "status"], name: "index_company_users_on_user_id_and_status"
    t.index ["user_id"], name: "index_company_users_on_user_id"
  end

  create_table "content_reports", force: :cascade do |t|
    t.bigint "reporter_id", null: false
    t.string "reportable_type", null: false
    t.bigint "reportable_id", null: false
    t.string "reason", null: false
    t.text "details"
    t.text "reported_url"
    t.text "content_snapshot"
    t.integer "status", default: 0, null: false
    t.bigint "reviewed_by_id"
    t.datetime "reviewed_at"
    t.text "resolution_notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reportable_type", "reportable_id"], name: "index_content_reports_on_reportable"
    t.index ["reporter_id"], name: "index_content_reports_on_reporter_id"
    t.index ["reviewed_by_id"], name: "index_content_reports_on_reviewed_by_id"
    t.index ["status", "created_at"], name: "index_content_reports_on_status_and_created_at"
  end

  create_table "contributor_roles", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_contributor_roles_on_lower_name", unique: true
    t.index ["code"], name: "index_contributor_roles_on_code", unique: true
  end

  create_table "curriculum_item_members", force: :cascade do |t|
    t.bigint "curriculum_item_id", null: false
    t.bigint "user_id"
    t.bigint "company_id"
    t.string "name", limit: 160, null: false
    t.string "role", limit: 120
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_curriculum_item_members_on_company_id"
    t.index ["curriculum_item_id"], name: "index_curriculum_item_members_on_curriculum_item_id"
    t.index ["user_id"], name: "index_curriculum_item_members_on_user_id"
  end

  create_table "curriculum_item_types", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.boolean "active", default: true, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active", "position"], name: "index_curriculum_item_types_on_active_and_position"
    t.index ["code"], name: "index_curriculum_item_types_on_code", unique: true
  end

  create_table "curriculum_items", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "journey_category_id"
    t.bigint "company_id"
    t.bigint "event_id"
    t.bigint "certificate_id"
    t.bigint "source_event_participant_id"
    t.string "title", null: false
    t.string "issuer"
    t.text "description"
    t.integer "visibility", default: 0, null: false
    t.integer "priority", default: 0, null: false
    t.date "started_on"
    t.date "ended_on"
    t.string "credential_code"
    t.string "credential_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "curriculum_item_type_id", null: false
    t.boolean "document_public", default: false, null: false
    t.string "document_note", limit: 500
    t.index ["certificate_id"], name: "index_curriculum_items_on_certificate_id"
    t.index ["company_id"], name: "index_curriculum_items_on_company_id"
    t.index ["curriculum_item_type_id"], name: "index_curriculum_items_on_curriculum_item_type_id"
    t.index ["event_id"], name: "index_curriculum_items_on_event_id"
    t.index ["journey_category_id"], name: "index_curriculum_items_on_journey_category_id"
    t.index ["source_event_participant_id"], name: "index_curriculum_items_on_source_event_participant_id"
    t.index ["user_id", "curriculum_item_type_id"], name: "index_curriculum_items_on_user_and_type"
    t.index ["user_id", "priority"], name: "index_curriculum_items_on_user_id_and_priority"
    t.index ["user_id", "source_event_participant_id"], name: "index_curriculum_items_on_user_and_participant", unique: true, where: "(source_event_participant_id IS NOT NULL)"
    t.index ["user_id"], name: "index_curriculum_items_on_user_id"
  end

  create_table "delphi_participant_groups", force: :cascade do |t|
    t.bigint "delphi_study_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["delphi_study_id"], name: "index_delphi_participant_groups_on_delphi_study_id"
  end

  create_table "delphi_participants", force: :cascade do |t|
    t.bigint "delphi_study_id", null: false
    t.bigint "user_id"
    t.string "name", null: false
    t.string "email", null: false
    t.string "token", null: false
    t.integer "status", default: 0, null: false
    t.datetime "invited_at"
    t.datetime "last_responded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "test", default: false, null: false
    t.text "qualifications"
    t.datetime "terms_accepted_at"
    t.bigint "last_finalized_round_id"
    t.bigint "delphi_participant_group_id"
    t.integer "round_access_count", default: 0, null: false
    t.bigint "last_accessed_round_id"
    t.index ["delphi_participant_group_id"], name: "index_delphi_participants_on_delphi_participant_group_id"
    t.index ["delphi_study_id", "user_id"], name: "index_delphi_participants_on_delphi_study_id_and_user_id", unique: true, where: "(user_id IS NOT NULL)"
    t.index ["delphi_study_id"], name: "index_delphi_participants_on_delphi_study_id"
    t.index ["last_accessed_round_id"], name: "index_delphi_participants_on_last_accessed_round_id"
    t.index ["last_finalized_round_id"], name: "index_delphi_participants_on_last_finalized_round_id"
    t.index ["token"], name: "index_delphi_participants_on_token", unique: true
    t.index ["user_id"], name: "index_delphi_participants_on_user_id"
  end

  create_table "delphi_responses", force: :cascade do |t|
    t.bigint "delphi_statement_id", null: false
    t.bigint "delphi_participant_id", null: false
    t.integer "score"
    t.text "comment"
    t.datetime "submitted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["delphi_participant_id"], name: "index_delphi_responses_on_delphi_participant_id"
    t.index ["delphi_statement_id", "delphi_participant_id"], name: "index_delphi_responses_on_statement_and_participant", unique: true
    t.index ["delphi_statement_id"], name: "index_delphi_responses_on_delphi_statement_id"
  end

  create_table "delphi_rounds", force: :cascade do |t|
    t.bigint "delphi_study_id", null: false
    t.integer "number", null: false
    t.integer "status", default: 0, null: false
    t.text "instructions"
    t.datetime "opened_at"
    t.datetime "closed_at"
    t.boolean "consensus_reached", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "title"
    t.string "judgment_question"
    t.date "estimated_start_date"
    t.date "estimated_end_date"
    t.datetime "last_reminder_sent_at"
    t.integer "last_reminder_count"
    t.index ["delphi_study_id", "number"], name: "index_delphi_rounds_on_delphi_study_id_and_number", unique: true
    t.index ["delphi_study_id"], name: "index_delphi_rounds_on_delphi_study_id"
  end

  create_table "delphi_statement_edits", force: :cascade do |t|
    t.bigint "delphi_statement_id", null: false
    t.bigint "user_id", null: false
    t.text "previous_body"
    t.text "new_body"
    t.text "previous_internal_notes"
    t.text "new_internal_notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["delphi_statement_id"], name: "index_delphi_statement_edits_on_delphi_statement_id"
    t.index ["user_id"], name: "index_delphi_statement_edits_on_user_id"
  end

  create_table "delphi_statements", force: :cascade do |t|
    t.bigint "delphi_round_id", null: false
    t.bigint "previous_statement_id"
    t.text "body", null: false
    t.integer "position", default: 0, null: false
    t.integer "origin", default: 0, null: false
    t.float "mean_score"
    t.float "median_score"
    t.float "std_dev"
    t.float "iqr"
    t.float "percent_agreement"
    t.boolean "consensus_reached", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "internal_notes"
    t.string "title"
    t.index ["delphi_round_id"], name: "index_delphi_statements_on_delphi_round_id"
    t.index ["previous_statement_id"], name: "index_delphi_statements_on_previous_statement_id"
  end

  create_table "delphi_studies", force: :cascade do |t|
    t.bigint "research_project_id", null: false
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.text "description"
    t.text "objective"
    t.integer "variant", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.integer "consensus_threshold", default: 70, null: false
    t.integer "scale_min", default: 1, null: false
    t.integer "scale_max", default: 5, null: false
    t.integer "max_rounds"
    t.text "stopping_criteria"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "public_token"
    t.boolean "results_public", default: false, null: false
    t.text "consent_terms"
    t.jsonb "scale_legends", default: {}, null: false
    t.date "estimated_start_date"
    t.date "estimated_end_date"
    t.boolean "hidden_from_researcher", default: false, null: false
    t.index ["public_token"], name: "index_delphi_studies_on_public_token", unique: true
    t.index ["research_project_id"], name: "index_delphi_studies_on_research_project_id"
    t.index ["user_id"], name: "index_delphi_studies_on_user_id"
  end

  create_table "discussion_comments", force: :cascade do |t|
    t.bigint "discussion_id", null: false
    t.bigint "user_id", null: false
    t.bigint "parent_id"
    t.text "body", null: false
    t.boolean "anonymous", default: false, null: false
    t.boolean "hidden", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["discussion_id", "created_at"], name: "index_discussion_comments_on_discussion_id_and_created_at"
    t.index ["discussion_id"], name: "index_discussion_comments_on_discussion_id"
    t.index ["parent_id"], name: "index_discussion_comments_on_parent_id"
    t.index ["user_id"], name: "index_discussion_comments_on_user_id"
  end

  create_table "discussions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.text "body", null: false
    t.boolean "anonymous", default: false, null: false
    t.integer "status", default: 0, null: false
    t.integer "comments_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["status", "updated_at"], name: "index_discussions_on_status_and_updated_at"
    t.index ["user_id"], name: "index_discussions_on_user_id"
  end

  create_table "editor_images", force: :cascade do |t|
    t.bigint "user_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_editor_images_on_user_id"
  end

  create_table "event_events", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.bigint "sub_event_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["event_id"], name: "index_event_events_on_event_id"
    t.index ["sub_event_id"], name: "index_event_events_on_sub_event_id"
  end

  create_table "event_participants", force: :cascade do |t|
    t.bigint "event_id", null: false
    t.string "name"
    t.string "document"
    t.string "document_type"
    t.string "phone"
    t.string "email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.boolean "approved", default: false
    t.json "attachments", default: []
    t.index ["event_id"], name: "index_event_participants_on_event_id"
    t.index ["user_id"], name: "index_event_participants_on_user_id"
  end

  create_table "events", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "name"
    t.text "description"
    t.datetime "start_date"
    t.datetime "end_date"
    t.string "venue_name"
    t.string "zip_code"
    t.string "address"
    t.string "address_number"
    t.string "address_obs"
    t.string "neighborhood"
    t.string "city"
    t.string "city_code"
    t.string "province"
    t.string "country"
    t.string "contact_email"
    t.string "contact_phone"
    t.boolean "is_online"
    t.string "online_link"
    t.integer "created_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "total_hours"
    t.string "speaker"
    t.decimal "value", default: "0.0"
    t.boolean "public", default: false
    t.boolean "done", default: false
    t.boolean "individual_certificate", default: false
    t.boolean "child", default: false
    t.boolean "user_authenticated", default: true
    t.boolean "multiple", default: false
    t.float "latitude"
    t.float "longitude"
    t.string "banner"
    t.boolean "individual_subscribe", default: true
    t.boolean "published", default: false
    t.boolean "finished", default: false
    t.boolean "need_files", default: true
    t.string "files_text", default: "Comprovante de pagamento da inscrição"
    t.index ["company_id"], name: "index_events_on_company_id"
  end

  create_table "follows", force: :cascade do |t|
    t.bigint "follower_id", null: false
    t.string "followable_type", null: false
    t.bigint "followable_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["followable_type", "followable_id"], name: "index_follows_on_followable"
    t.index ["follower_id", "followable_type", "followable_id"], name: "index_follows_uniqueness", unique: true
    t.index ["follower_id"], name: "index_follows_on_follower_id"
  end

  create_table "help_contents", force: :cascade do |t|
    t.string "key", null: false
    t.string "locale", null: false
    t.string "title", null: false
    t.boolean "published", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key", "locale"], name: "index_help_contents_on_key_and_locale", unique: true
  end

  create_table "issue_comments", force: :cascade do |t|
    t.bigint "issue_id", null: false
    t.bigint "user_id", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["issue_id", "created_at"], name: "index_issue_comments_on_issue_id_and_created_at"
    t.index ["issue_id"], name: "index_issue_comments_on_issue_id"
    t.index ["user_id"], name: "index_issue_comments_on_user_id"
  end

  create_table "issues", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "vehicle_id"
    t.bigint "responsible_id"
    t.bigint "created_by_id", null: false
    t.string "title", null: false
    t.text "description", null: false
    t.integer "issue_type", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.integer "priority", default: 1, null: false
    t.date "due_on"
    t.integer "issue_comments_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "due_on"], name: "index_issues_on_company_id_and_due_on"
    t.index ["company_id", "priority"], name: "index_issues_on_company_id_and_priority"
    t.index ["company_id", "status", "updated_at"], name: "index_issues_on_company_id_and_status_and_updated_at"
    t.index ["company_id"], name: "index_issues_on_company_id"
    t.index ["created_by_id"], name: "index_issues_on_created_by_id"
    t.index ["responsible_id"], name: "index_issues_on_responsible_id"
    t.index ["vehicle_id"], name: "index_issues_on_vehicle_id"
  end

  create_table "journey_categories", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.string "color", default: "#4f46e5", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "name"], name: "index_journey_categories_on_user_id_and_name", unique: true
    t.index ["user_id", "position"], name: "index_journey_categories_on_user_id_and_position"
    t.index ["user_id"], name: "index_journey_categories_on_user_id"
  end

  create_table "journey_profile_links", force: :cascade do |t|
    t.bigint "journey_profile_id", null: false
    t.bigint "profile_link_type_id", null: false
    t.string "label"
    t.string "url", limit: 2048, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["journey_profile_id", "profile_link_type_id"], name: "index_profile_links_on_profile_and_type", unique: true
    t.index ["journey_profile_id"], name: "index_journey_profile_links_on_journey_profile_id"
    t.index ["profile_link_type_id"], name: "index_journey_profile_links_on_profile_link_type_id"
  end

  create_table "journey_profiles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "slug", null: false
    t.string "headline"
    t.text "bio"
    t.boolean "public", default: false, null: false
    t.boolean "show_email", default: false, null: false
    t.boolean "show_institutions", default: true, null: false
    t.boolean "show_research", default: true, null: false
    t.boolean "show_curriculum", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "show_links", default: true, null: false
    t.integer "views_count", default: 0, null: false
    t.string "research_areas", limit: 500
    t.index ["slug"], name: "index_journey_profiles_on_slug", unique: true
    t.index ["user_id"], name: "index_journey_profiles_on_user_id", unique: true
  end

  create_table "lattes_imports", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "lattes_id", limit: 16, null: false
    t.string "person_name"
    t.date "lattes_updated_on"
    t.jsonb "entries", default: [], null: false
    t.datetime "fetched_at"
    t.datetime "imported_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "lattes_id"], name: "index_lattes_imports_on_user_id_and_lattes_id", unique: true
    t.index ["user_id"], name: "index_lattes_imports_on_user_id"
  end

  create_table "links", force: :cascade do |t|
    t.string "original_url"
    t.boolean "use_redirect"
    t.string "token"
    t.integer "created_by"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "company_id", null: false
    t.integer "access_count"
    t.index ["company_id"], name: "index_links_on_company_id"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "sender_id", null: false
    t.bigint "recipient_id", null: false
    t.text "body", null: false
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["recipient_id", "created_at"], name: "index_messages_on_recipient_id_and_created_at"
    t.index ["recipient_id", "read_at"], name: "index_messages_on_recipient_id_and_read_at"
    t.index ["recipient_id"], name: "index_messages_on_recipient_id"
    t.index ["sender_id", "created_at"], name: "index_messages_on_sender_id_and_created_at"
    t.index ["sender_id"], name: "index_messages_on_sender_id"
  end

  create_table "navigation_favorites", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "key", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "key"], name: "index_navigation_favorites_on_user_id_and_key", unique: true
    t.index ["user_id"], name: "index_navigation_favorites_on_user_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "actor_id"
    t.string "notifiable_type"
    t.bigint "notifiable_id"
    t.string "kind", null: false
    t.string "title", null: false
    t.string "body_excerpt"
    t.string "url", null: false
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["actor_id"], name: "index_notifications_on_actor_id"
    t.index ["notifiable_type", "notifiable_id"], name: "index_notifications_on_notifiable"
    t.index ["user_id", "actor_id", "kind"], name: "index_notifications_on_user_id_and_actor_id_and_kind"
    t.index ["user_id", "read_at"], name: "index_notifications_on_user_id_and_read_at"
    t.index ["user_id", "updated_at"], name: "index_notifications_on_user_id_and_updated_at"
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "platform_rules", force: :cascade do |t|
    t.string "key", null: false
    t.string "name", null: false
    t.text "description"
    t.string "value", null: false
    t.string "value_type", default: "boolean", null: false
    t.boolean "active", default: true, null: false
    t.bigint "updated_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_platform_rules_on_key", unique: true
    t.index ["updated_by_id"], name: "index_platform_rules_on_updated_by_id"
  end

  create_table "profile_link_types", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.string "icon_class"
    t.string "placeholder"
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active", "position"], name: "index_profile_link_types_on_active_and_position"
    t.index ["code"], name: "index_profile_link_types_on_code", unique: true
    t.index ["name"], name: "index_profile_link_types_on_name", unique: true
  end

  create_table "profile_seo_settings", force: :cascade do |t|
    t.string "site_name", default: "Speck Hub Educacional", null: false
    t.string "title_template", default: "%{name} | %{site_name}", null: false
    t.text "description_template", default: "%{headline} %{bio}", null: false
    t.text "keywords"
    t.string "default_image_url"
    t.string "google_site_verification"
    t.boolean "allow_indexing", default: true, null: false
    t.bigint "updated_by_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["updated_by_id"], name: "index_profile_seo_settings_on_updated_by_id"
  end

  create_table "radar_item_links", force: :cascade do |t|
    t.bigint "radar_item_id", null: false
    t.bigint "research_project_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["radar_item_id", "research_project_id"], name: "idx_on_radar_item_id_research_project_id_0aa78fdb1a", unique: true
    t.index ["research_project_id"], name: "index_radar_item_links_on_research_project_id"
  end

  create_table "radar_items", force: :cascade do |t|
    t.bigint "user_id"
    t.integer "kind", default: 0, null: false
    t.string "name", null: false
    t.string "impact"
    t.string "url"
    t.string "submission_url"
    t.string "template_url"
    t.date "submission_on"
    t.date "notification_on"
    t.date "starts_on"
    t.date "ends_on"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "company_id"
    t.string "acronym"
    t.integer "year"
    t.string "acronym_key"
    t.string "url_key"
    t.integer "identity_year"
    t.uuid "identity_key", null: false
    t.bigint "parent_id"
    t.boolean "shared_publicly", default: false, null: false
    t.date "camera_ready_on"
    t.index ["company_id"], name: "index_radar_items_on_company_id"
    t.index ["created_at"], name: "index_radar_items_on_created_at_when_shared", where: "shared_publicly"
    t.index ["identity_key"], name: "index_radar_items_on_identity_key"
    t.index ["identity_year", "acronym_key"], name: "index_radar_items_on_identity_year_and_acronym_key"
    t.index ["identity_year", "url_key"], name: "index_radar_items_on_identity_year_and_url_key"
    t.index ["parent_id"], name: "index_radar_items_on_parent_id"
    t.index ["user_id"], name: "index_radar_items_on_user_id"
  end

  create_table "radar_pins", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "company_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_radar_pins_on_company_id"
    t.index ["user_id", "company_id"], name: "index_radar_pins_on_user_id_and_company_id", unique: true
    t.index ["user_id"], name: "index_radar_pins_on_user_id_when_personal", unique: true, where: "(company_id IS NULL)"
  end

  create_table "radar_subscriptions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "radar_item_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["radar_item_id"], name: "index_radar_subscriptions_on_radar_item_id"
    t.index ["user_id", "radar_item_id"], name: "index_radar_subscriptions_on_user_id_and_radar_item_id", unique: true
  end

  create_table "reading_circle_analyses", force: :cascade do |t|
    t.bigint "reading_circle_participant_id", null: false
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reading_circle_participant_id"], name: "index_reading_circle_analyses_on_reading_circle_participant_id", unique: true
  end

  create_table "reading_circle_participants", force: :cascade do |t|
    t.bigint "reading_circle_id", null: false
    t.bigint "user_id"
    t.string "name", null: false
    t.string "email"
    t.string "token", null: false
    t.integer "source", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "invited_at"
    t.datetime "submitted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reading_circle_id", "user_id"], name: "idx_on_reading_circle_id_user_id_9a3e164c15", unique: true, where: "(user_id IS NOT NULL)"
    t.index ["reading_circle_id"], name: "index_reading_circle_participants_on_reading_circle_id"
    t.index ["token"], name: "index_reading_circle_participants_on_token", unique: true
    t.index ["user_id"], name: "index_reading_circle_participants_on_user_id"
  end

  create_table "reading_circles", force: :cascade do |t|
    t.bigint "research_project_id", null: false
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.text "description"
    t.text "conclusion"
    t.integer "status", default: 0, null: false
    t.string "public_token", null: false
    t.boolean "open_link_enabled", default: false, null: false
    t.date "due_date"
    t.datetime "closed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["public_token"], name: "index_reading_circles_on_public_token", unique: true
    t.index ["research_project_id"], name: "index_reading_circles_on_research_project_id"
    t.index ["user_id"], name: "index_reading_circles_on_user_id"
  end

  create_table "research_contributors", force: :cascade do |t|
    t.string "contributable_type", null: false
    t.bigint "contributable_id", null: false
    t.bigint "user_id"
    t.string "name", null: false
    t.string "email"
    t.string "affiliation"
    t.string "orcid"
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "notify_by_email", default: true, null: false
    t.integer "status", default: 1, null: false
    t.bigint "company_id"
    t.bigint "contributor_role_id", null: false
    t.index ["company_id"], name: "index_research_contributors_on_company_id"
    t.index ["contributable_type", "contributable_id", "user_id"], name: "idx_unique_registered_research_contributor", unique: true, where: "(user_id IS NOT NULL)"
    t.index ["contributable_type", "contributable_id"], name: "index_research_contributors_on_contributable"
    t.index ["contributor_role_id"], name: "index_research_contributors_on_contributor_role_id"
    t.index ["user_id"], name: "index_research_contributors_on_user_id"
  end

  create_table "research_institutions", force: :cascade do |t|
    t.string "contributable_type", null: false
    t.bigint "contributable_id", null: false
    t.bigint "company_id", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_research_institutions_on_company_id"
    t.index ["contributable_type", "contributable_id", "company_id"], name: "idx_unique_research_institution", unique: true
    t.index ["contributable_type", "contributable_id"], name: "index_research_institutions_on_contributable"
  end

  create_table "research_portfolios", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.text "description"
    t.integer "status", default: 0, null: false
    t.date "started_on"
    t.date "ended_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "research_project_type_id", null: false
    t.index ["research_project_type_id"], name: "index_research_portfolios_on_research_project_type_id"
    t.index ["user_id", "name"], name: "index_research_portfolios_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_research_portfolios_on_user_id"
  end

  create_table "research_project_types", force: :cascade do |t|
    t.string "name", null: false
    t.string "code", null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_research_project_types_on_lower_name", unique: true
    t.index ["code"], name: "index_research_project_types_on_code", unique: true
  end

  create_table "research_project_update_comments", force: :cascade do |t|
    t.bigint "research_project_update_id", null: false
    t.bigint "user_id", null: false
    t.text "body"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["research_project_update_id"], name: "idx_on_research_project_update_id_7785d75a37"
    t.index ["user_id"], name: "index_research_project_update_comments_on_user_id"
  end

  create_table "research_project_updates", force: :cascade do |t|
    t.bigint "research_project_id", null: false
    t.bigint "user_id", null: false
    t.text "body"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "priority", default: 0, null: false
    t.index ["research_project_id"], name: "index_research_project_updates_on_research_project_id"
    t.index ["user_id"], name: "index_research_project_updates_on_user_id"
  end

  create_table "research_projects", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "journey_category_id"
    t.string "title", null: false
    t.text "summary"
    t.text "authors"
    t.string "journal"
    t.string "doi"
    t.string "url"
    t.integer "status", default: 0, null: false
    t.integer "visibility", default: 0, null: false
    t.integer "priority", default: 0, null: false
    t.date "started_on"
    t.date "submitted_on"
    t.date "approved_on"
    t.date "published_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "published_social_media", default: false, null: false
    t.text "citation"
    t.string "submission_owner"
    t.string "research_type"
    t.string "event_name"
    t.string "event_url"
    t.date "event_on"
    t.text "notes"
    t.bigint "research_portfolio_id"
    t.boolean "notify_by_email", default: true, null: false
    t.integer "views_count", default: 0, null: false
    t.date "camera_ready_on"
    t.date "presentation_on"
    t.index ["journey_category_id"], name: "index_research_projects_on_journey_category_id"
    t.index ["research_portfolio_id"], name: "index_research_projects_on_research_portfolio_id"
    t.index ["user_id", "priority"], name: "index_research_projects_on_user_id_and_priority"
    t.index ["user_id", "status"], name: "index_research_projects_on_user_id_and_status"
    t.index ["user_id"], name: "index_research_projects_on_user_id"
  end

  create_table "supporters", force: :cascade do |t|
    t.string "name", null: false
    t.string "url", limit: 2048
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active", "position"], name: "index_supporters_on_active_and_position"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "unconfirmed_email"
    t.integer "failed_attempts", default: 0, null: false
    t.string "unlock_token"
    t.datetime "locked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "authentication_token"
    t.string "name"
    t.date "born"
    t.boolean "terms"
    t.integer "role", default: 2
    t.string "address"
    t.string "phone"
    t.string "city"
    t.string "city_code"
    t.string "zip_code"
    t.string "province"
    t.string "country"
    t.string "address_number"
    t.string "address_obs"
    t.string "neighborhood"
    t.boolean "accepted_terms", default: true
    t.datetime "accepted_date", default: "2025-02-15 14:32:10"
    t.boolean "receive_news", default: true
    t.boolean "receive_course_alerts", default: true
    t.string "photo"
    t.string "document"
    t.string "document_type"
    t.boolean "active", default: true, null: false
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["unlock_token"], name: "index_users_on_unlock_token", unique: true
  end

  create_table "vehicles", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "owner_id"
    t.bigint "driver_id"
    t.string "plate", null: false
    t.string "renavam"
    t.string "chassis"
    t.string "make", null: false
    t.string "model", null: false
    t.integer "year"
    t.string "category", null: false
    t.integer "operational_status", default: 0, null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id", "chassis"], name: "index_vehicles_on_company_id_and_chassis", unique: true, where: "(chassis IS NOT NULL)"
    t.index ["company_id", "operational_status"], name: "index_vehicles_on_company_id_and_operational_status"
    t.index ["company_id", "plate"], name: "index_vehicles_on_company_id_and_plate", unique: true
    t.index ["company_id", "renavam"], name: "index_vehicles_on_company_id_and_renavam", unique: true, where: "(renavam IS NOT NULL)"
    t.index ["company_id"], name: "index_vehicles_on_company_id"
    t.index ["driver_id"], name: "index_vehicles_on_driver_id"
    t.index ["owner_id"], name: "index_vehicles_on_owner_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "certificate_templates", "companies"
  add_foreign_key "certificate_templates", "users"
  add_foreign_key "certificates", "certificate_templates"
  add_foreign_key "certificates", "events"
  add_foreign_key "company_relationships", "companies", column: "child_company_id"
  add_foreign_key "company_relationships", "companies", column: "parent_company_id"
  add_foreign_key "company_relationships", "companies", column: "requester_company_id"
  add_foreign_key "company_role_permissions", "company_roles"
  add_foreign_key "company_roles", "companies"
  add_foreign_key "company_users", "companies"
  add_foreign_key "company_users", "company_roles"
  add_foreign_key "company_users", "users"
  add_foreign_key "company_users", "users", column: "requested_by_id"
  add_foreign_key "content_reports", "users", column: "reporter_id"
  add_foreign_key "content_reports", "users", column: "reviewed_by_id"
  add_foreign_key "curriculum_item_members", "companies"
  add_foreign_key "curriculum_item_members", "curriculum_items"
  add_foreign_key "curriculum_item_members", "users"
  add_foreign_key "curriculum_items", "certificates"
  add_foreign_key "curriculum_items", "companies"
  add_foreign_key "curriculum_items", "curriculum_item_types"
  add_foreign_key "curriculum_items", "event_participants", column: "source_event_participant_id"
  add_foreign_key "curriculum_items", "events"
  add_foreign_key "curriculum_items", "journey_categories"
  add_foreign_key "curriculum_items", "users"
  add_foreign_key "delphi_participant_groups", "delphi_studies"
  add_foreign_key "delphi_participants", "delphi_participant_groups"
  add_foreign_key "delphi_participants", "delphi_rounds", column: "last_accessed_round_id"
  add_foreign_key "delphi_participants", "delphi_rounds", column: "last_finalized_round_id"
  add_foreign_key "delphi_participants", "delphi_studies"
  add_foreign_key "delphi_participants", "users"
  add_foreign_key "delphi_responses", "delphi_participants"
  add_foreign_key "delphi_responses", "delphi_statements"
  add_foreign_key "delphi_rounds", "delphi_studies"
  add_foreign_key "delphi_statement_edits", "delphi_statements"
  add_foreign_key "delphi_statement_edits", "users"
  add_foreign_key "delphi_statements", "delphi_rounds"
  add_foreign_key "delphi_statements", "delphi_statements", column: "previous_statement_id", on_delete: :nullify
  add_foreign_key "delphi_studies", "research_projects"
  add_foreign_key "delphi_studies", "users"
  add_foreign_key "discussion_comments", "discussion_comments", column: "parent_id"
  add_foreign_key "discussion_comments", "discussions"
  add_foreign_key "discussion_comments", "users"
  add_foreign_key "discussions", "users"
  add_foreign_key "editor_images", "users", on_delete: :nullify
  add_foreign_key "event_events", "events"
  add_foreign_key "event_events", "events", column: "sub_event_id"
  add_foreign_key "event_participants", "events"
  add_foreign_key "event_participants", "users"
  add_foreign_key "events", "companies"
  add_foreign_key "follows", "users", column: "follower_id"
  add_foreign_key "issue_comments", "issues"
  add_foreign_key "issue_comments", "users"
  add_foreign_key "issues", "companies"
  add_foreign_key "issues", "users", column: "created_by_id"
  add_foreign_key "issues", "users", column: "responsible_id"
  add_foreign_key "issues", "vehicles"
  add_foreign_key "journey_categories", "users"
  add_foreign_key "journey_profile_links", "journey_profiles"
  add_foreign_key "journey_profile_links", "profile_link_types"
  add_foreign_key "journey_profiles", "users"
  add_foreign_key "lattes_imports", "users"
  add_foreign_key "links", "companies"
  add_foreign_key "messages", "users", column: "recipient_id"
  add_foreign_key "messages", "users", column: "sender_id"
  add_foreign_key "navigation_favorites", "users"
  add_foreign_key "notifications", "users"
  add_foreign_key "notifications", "users", column: "actor_id"
  add_foreign_key "platform_rules", "users", column: "updated_by_id"
  add_foreign_key "profile_seo_settings", "users", column: "updated_by_id"
  add_foreign_key "radar_item_links", "radar_items"
  add_foreign_key "radar_item_links", "research_projects"
  add_foreign_key "radar_items", "companies"
  add_foreign_key "radar_items", "radar_items", column: "parent_id"
  add_foreign_key "radar_items", "users"
  add_foreign_key "radar_pins", "companies"
  add_foreign_key "radar_pins", "users"
  add_foreign_key "radar_subscriptions", "radar_items"
  add_foreign_key "radar_subscriptions", "users"
  add_foreign_key "reading_circle_analyses", "reading_circle_participants"
  add_foreign_key "reading_circle_participants", "reading_circles"
  add_foreign_key "reading_circle_participants", "users"
  add_foreign_key "reading_circles", "research_projects"
  add_foreign_key "reading_circles", "users"
  add_foreign_key "research_contributors", "companies"
  add_foreign_key "research_contributors", "contributor_roles"
  add_foreign_key "research_contributors", "users"
  add_foreign_key "research_institutions", "companies"
  add_foreign_key "research_portfolios", "research_project_types"
  add_foreign_key "research_portfolios", "users"
  add_foreign_key "research_project_update_comments", "research_project_updates"
  add_foreign_key "research_project_update_comments", "users"
  add_foreign_key "research_project_updates", "research_projects"
  add_foreign_key "research_project_updates", "users"
  add_foreign_key "research_projects", "journey_categories"
  add_foreign_key "research_projects", "research_portfolios"
  add_foreign_key "research_projects", "users"
  add_foreign_key "vehicles", "companies"
  add_foreign_key "vehicles", "users", column: "driver_id"
  add_foreign_key "vehicles", "users", column: "owner_id"
end
