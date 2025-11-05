
// ============================================================================
// AEMS - PHASES 7-13: REMAINING TABLES
// ============================================================================
// AI & Coaching, Storytelling, Gamification, Messaging, Governance, 
// Schema Registry, System Configuration
// Creation Order: 30-57
// ============================================================================

// ============================================================================
// PHASE 7: AI & COACHING (Tables 30-33)
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 30: ai_coaching_sessions
// ----------------------------------------------------------------------------
// Purpose: Active AI training sessions (product coaching, market simulation, etc.)
// Dependencies: profiles
// ----------------------------------------------------------------------------

table ai_coaching_sessions {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id
    text training_type filters=trim  // Enum: product_coaching|heritage_mapping|pricing_simulation|market_readiness
    text? input_type filters=trim  // Enum: audio|text|upload
    text? ai_model_version filters=trim  // Which AI model used
    timestamp session_start
    timestamp? session_end
    int? user_feedback_rating  // 1-5 rating
    json? suggestions_accepted  // Array of suggestions user accepted
    text? session_summary  // AI-generated session summary
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "session_start", op: "desc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 31: ai_suggestions
// ----------------------------------------------------------------------------
// Purpose: Passive AI guidance (field-level suggestions, micro-improvements)
// Dependencies: profiles
// ----------------------------------------------------------------------------

table ai_suggestions {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id
    text trigger_context filters=trim  // Which field/activity triggered (e.g., "biography_native")
    text suggestion_text  // AI-generated suggestion
    text? source_model filters=trim  // AI model that generated suggestion
    text? action_taken filters=trim  // Enum: accepted|ignored|dismissed
    text? importance_level filters=trim  // Enum: low|medium|high|critical
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "created_at", op: "desc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 32: ai_models_registry
// ----------------------------------------------------------------------------
// Purpose: Track AI model versions and configurations
// Dependencies: None
// ----------------------------------------------------------------------------

table ai_models_registry {
  auth = false
  
  schema {
    int id
    text model_name filters=trim  // Name of AI model
    text model_version filters=trim  // Version number
    text? model_purpose filters=trim  // What model does (translation, coaching, etc.)
    json? model_config  // Configuration parameters
    timestamp deployed_at
    bool is_active
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "model_name", op: "asc"}, {name: "is_active", op: "desc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 33: ai_feedback_logs
// ----------------------------------------------------------------------------
// Purpose: User feedback on AI suggestions for model improvement
// Dependencies: profiles, ai_suggestions
// ----------------------------------------------------------------------------

table ai_feedback_logs {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id
    int? ai_suggestion_id  // FK → ai_suggestions.id
    text feedback_type filters=trim  // Enum: helpful|not_helpful|incorrect|offensive
    text? feedback_text  // User's explanation
    bool? flagged_for_review  // Needs human review
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "ai_suggestion_id", op: "asc"}]},
    {type: "btree", field: [{name: "feedback_type", op: "asc"}]}
  ]
}

// ============================================================================
// PHASE 8: STORYTELLING & MEDIA (Tables 34-38)
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 34: story_archetypes
// ----------------------------------------------------------------------------
// Purpose: Cultural story frameworks (Hero's Journey, Sacred Lineage, etc.)
// Dependencies: None
// ----------------------------------------------------------------------------

table story_archetypes {
  auth = false
  
  schema {
    int id
    text archetype_name filters=trim  // Name (e.g., "Hero's Journey", "Resilience in Exile")
    text? archetype_description  // Description of story structure
    json? cultural_tags  // Array of cultural contexts where archetype fits
    json? audience_targets  // Array of audience demographics
    bool is_active
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "archetype_name", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 35: stories
// ----------------------------------------------------------------------------
// Purpose: AI-generated artisan stories for social media and marketing
// Dependencies: profiles, products, story_archetypes
// ----------------------------------------------------------------------------

table stories {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id (artisan)
    int? product_id  // FK → products.id (if product-specific)
    int? archetype_id  // FK → story_archetypes.id
    text input_type filters=trim  // Enum: audio|video|transcript|text
    int? source_interview_id  // FK → artisan_interview_sessions.id
    json? audience_profile  // Array: target demographics, regions, platforms
    text? story_strategy filters=trim  // Enum: aspirational|educational|advocacy|testimonial
    json? key_emotional_tags  // Array of emotion tags
    text? narrative_outline  // Story structure/outline
    text story_script  // Final story text
    json? visual_mapping  // Array of visual element suggestions
    text? status filters=trim  // Enum: draft|generated|approved|published
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "created_at", op: "desc"}]},
    {type: "btree", field: [{name: "status", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 36: story_versions
// ----------------------------------------------------------------------------
// Purpose: A/B testing variants of stories
// Dependencies: stories
// ----------------------------------------------------------------------------

table story_versions {
  auth = false
  
  schema {
    int id
    int story_id  // FK → stories.id
    text version_label filters=trim  // e.g., "Version A", "Short Form", "TikTok"
    text story_script_variant  // Alternative story text
    int? target_duration_seconds  // Optimized duration
    text? platform_target filters=trim  // Specific platform (TikTok, Instagram, etc.)
    json? engagement_stats  // Object: {views, likes, shares, comments}
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "story_id", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 37: social_publishing_log
// ----------------------------------------------------------------------------
// Purpose: Track auto-posted stories across social platforms
// Dependencies: stories, profiles
// ----------------------------------------------------------------------------

table social_publishing_log {
  auth = false
  
  schema {
    int id
    int story_id  // FK → stories.id
    int user_id  // FK → profiles.id (artisan whose story it is)
    text channel_type filters=trim  // Enum: facebook|instagram|tiktok|youtube|twitter|linkedin
    text? account_id filters=trim  // Social account identifier
    timestamp? post_timestamp  // When posted
    text status filters=trim  // Enum: queued|published|failed
    text? post_url filters=trim  // Link to published post
    bool? boost_flag  // Marked for promotion/boost
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "story_id", op: "asc"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "post_timestamp", op: "desc"}]},
    {type: "btree", field: [{name: "status", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 38: media_engagement_metrics
// ----------------------------------------------------------------------------
// Purpose: Track likes, shares, comments on published stories
// Dependencies: stories
// ----------------------------------------------------------------------------

table media_engagement_metrics {
  auth = false
  
  schema {
    int id
    int story_id  // FK → stories.id
    int? publish_log_id  // FK → social_publishing_log.id
    text platform filters=trim  // Which platform
    int? views_count
    int? likes_count
    int? shares_count
    int? comments_count
    int? saves_count
    float? engagement_rate  // Calculated metric
    timestamp metrics_date  // When metrics captured
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "story_id", op: "asc"}, {name: "metrics_date", op: "desc"}]},
    {type: "btree", field: [{name: "platform", op: "asc"}]}
  ]
}

// ============================================================================
// PHASE 9: GAMIFICATION & AWARDS (Tables 39-41)
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 39: gamification_tiers
// ----------------------------------------------------------------------------
// Purpose: Award levels (country finalist, regional champion, global nominee, etc.)
// Dependencies: None
// ----------------------------------------------------------------------------

table gamification_tiers {
  auth = false
  
  schema {
    int id
    text tier_name filters=trim  // e.g., "Country Finalist", "Global Nominee"
    int tier_level  // Numeric level (1, 2, 3, ..., higher = more prestigious)
    text? tier_description  // What this tier represents
    int? min_points_required  // Minimum points to reach tier
    json? benefits  // Array of benefits/perks at this tier
    text? badge_icon_url filters=trim  // Badge image
    bool is_active
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "tier_level", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 40: user_progress_scores
// ----------------------------------------------------------------------------
// Purpose: Track profile/DPP completion, interview richness, engagement scores
// Dependencies: profiles
// ----------------------------------------------------------------------------

table user_progress_scores {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id
    float? profile_completion_score  // 0-100%
    float? dpp_completeness_score  // 0-100%
    float? interview_richness_score  // 0-100%
    float? video_sharing_engagement  // Engagement metric
    int? total_points  // Cumulative gamification points
    int? current_tier_id  // FK → gamification_tiers.id
    bool? opt_in_to_award  // User opted in to awards
    timestamp last_calculated
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "user_id"}]},
    {type: "btree", field: [{name: "total_points", op: "desc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 41: awards_log
// ----------------------------------------------------------------------------
// Purpose: Track award assignments and recognition
// Dependencies: profiles, gamification_tiers
// ----------------------------------------------------------------------------

table awards_log {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id
    int tier_id  // FK → gamification_tiers.id
    text award_reason filters=trim  // Why awarded
    timestamp awarded_date
    bool? publicly_announced  // Announced on platform
    text? announcement_url filters=trim  // Link to announcement
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "awarded_date", op: "desc"}]},
    {type: "btree", field: [{name: "tier_id", op: "asc"}]}
  ]
}

// ============================================================================
// PHASE 10: MESSAGING & NOTIFICATIONS (Tables 42-45)
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 42: message_templates
// ----------------------------------------------------------------------------
// Purpose: Multilingual notification templates
// Dependencies: translation_languages
// ----------------------------------------------------------------------------

table message_templates {
  auth = false
  
  schema {
    int id
    text template_key filters=trim  // Unique identifier (e.g., "welcome_email")
    text? template_category filters=trim  // Enum: onboarding|reminder|alert|campaign
    json template_content_multilingual  // Object: {en: "Welcome!", sw: "Karibu!"}
    text? delivery_type filters=trim  // Enum: email|sms|in_app|whatsapp
    json? target_user_types  // Array of user types
    bool is_active
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "template_key"}]},
    {type: "btree", field: [{name: "template_category", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 43: messages
// ----------------------------------------------------------------------------
// Purpose: User-to-user messaging
// Dependencies: profiles
// ----------------------------------------------------------------------------

table messages {
  auth = false
  
  schema {
    int id
    int sender_user_id  // FK → profiles.id
    int receiver_user_id  // FK → profiles.id
    text message_type filters=trim  // Enum: direct|system|support
    text message_content  // Message text
    int? linked_object_id  // Optional reference (interview_id, product_id, etc.)
    text? linked_object_type filters=trim  // What type of object
    bool is_read
    timestamp sent_at
    timestamp? read_at
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "receiver_user_id", op: "asc"}, {name: "is_read", op: "asc"}, {name: "sent_at", op: "desc"}]},
    {type: "btree", field: [{name: "sender_user_id", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 44: notifications
// ----------------------------------------------------------------------------
// Purpose: System-generated notifications
// Dependencies: profiles, message_templates
// ----------------------------------------------------------------------------

table notifications {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id
    int? template_id  // FK → message_templates.id
    text notification_type filters=trim  // Enum: system|achievement|reminder|alert
    text notification_title filters=trim
    text notification_body
    text? action_url filters=trim  // Link to action (e.g., profile page)
    bool is_read
    timestamp sent_at
    timestamp? read_at
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "is_read", op: "asc"}, {name: "sent_at", op: "desc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 45: notification_settings
// ----------------------------------------------------------------------------
// Purpose: User preferences for notification channels
// Dependencies: profiles
// ----------------------------------------------------------------------------

table notification_settings {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id
    json notification_channels  // Object: {email: true, sms: false, in_app: true, whatsapp: true}
    text? preferred_language filters=trim  // ISO 639 code
    json? notification_categories  // Array of categories user wants
    text? notification_frequency filters=trim  // Enum: immediate|daily|weekly|off
    timestamp? snooze_until  // Temporary pause
    bool? archived_flag
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "user_id"}]}
  ]
}

// ============================================================================
// PHASE 11: GOVERNANCE & TRUST (Tables 46-49)
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 46: governance_flags
// ----------------------------------------------------------------------------
// Purpose: Content/tone violation alerts for manual review
// Dependencies: profiles
// ----------------------------------------------------------------------------

table governance_flags {
  auth = false
  
  schema {
    int id
    int? user_id  // FK → profiles.id (user whose content flagged)
    text flag_type filters=trim  // Enum: tone_violation|cultural_sensitivity|ip_violation|data_privacy
    text trigger_event filters=trim  // What triggered flag (e.g., "sensitive_field_entry")
    text? assigned_queue filters=trim  // Enum: privacy_review|ip_review|tone_review
    bool? user_alert_sent  // Alert sent to user
    text? admin_review_log  // Admin notes
    bool? violation_acknowledged  // User acknowledged issue
    text? resolution_status filters=trim  // Enum: pending|resolved|escalated
    timestamp flagged_at
    timestamp? resolved_at
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "flagged_at", op: "desc"}]},
    {type: "btree", field: [{name: "flag_type", op: "asc"}]},
    {type: "btree", field: [{name: "resolution_status", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 47: trust_dynamics_log
// ----------------------------------------------------------------------------
// Purpose: Track trust signals throughout platform
// Dependencies: profiles
// ----------------------------------------------------------------------------

table trust_dynamics_log {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id
    text trust_signal_type filters=trim  // Enum: profile_edit|consent_update|field_correction|engagement
    float? signal_value  // Numeric value of signal
    text? trust_context  // Additional context
    text? resolution_status filters=trim  // If signal indicates issue
    timestamp signal_timestamp
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "signal_timestamp", op: "desc"}]},
    {type: "btree", field: [{name: "trust_signal_type", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 48: verification_queue
// ----------------------------------------------------------------------------
// Purpose: Manual review queue for profiles, products, claims
// Dependencies: profiles, products
// ----------------------------------------------------------------------------

table verification_queue {
  auth = false
  
  schema {
    int id
    text object_type filters=trim  // Enum: profile|product|organization|claim
    int object_id  // ID of object being verified
    int? submitted_by_user_id  // FK → profiles.id
    text verification_type filters=trim  // Enum: identity|skill|product_authenticity|cultural_claim
    text status filters=trim  // Enum: pending|in_review|verified|rejected
    int? reviewer_user_id  // FK → profiles.id (who reviewed)
    text? reviewer_notes
    timestamp submitted_at
    timestamp? reviewed_at
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "status", op: "asc"}, {name: "submitted_at", op: "asc"}]},
    {type: "btree", field: [{name: "object_type", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 49: advisory_council
// ----------------------------------------------------------------------------
// Purpose: Governance advisors and expert contributors
// Dependencies: profiles
// ----------------------------------------------------------------------------

table advisory_council {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id
    text area_of_expertise filters=trim  // Domain expertise
    text? contribution_type filters=trim  // Enum: guideline|narrative|review|consultation
    json? approved_for  // Array: [LLM, storytelling, governance, training]
    bool is_active
    timestamp appointed_date
    timestamp? term_end_date
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}]},
    {type: "btree", field: [{name: "is_active", op: "desc"}]}
  ]
}

// ============================================================================
// PHASE 12: SCHEMA REGISTRY (Tables 50-52)
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 50: schema_registry
// ----------------------------------------------------------------------------
// Purpose: Track all schema objects (tables, fields, dropdowns, UI components)
// Dependencies: profiles
// ----------------------------------------------------------------------------

table schema_registry {
  auth = false
  
  schema {
    int id
    text object_type filters=trim  // Enum: table|field|dropdown|ui_component
    text object_name filters=trim  // Name (e.g., "artisans", "product_materials")
    text? parent_table_name filters=trim  // If field, which table it belongs to
    text? description  // One-line summary
    text? notes_text  // Longer explanation of purpose
    int? created_by_user_id  // FK → profiles.id
    text? source_module filters=trim  // Enum: Xano|WeWeb|Notion|Other
    text status filters=trim  // Enum: active|deprecated
    bool? duplicate_warning_flag  // Potential duplicate
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "object_type", op: "asc"}, {name: "object_name", op: "asc"}]},
    {type: "btree", field: [{name: "status", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 51: schema_audit_log
// ----------------------------------------------------------------------------
// Purpose: Audit trail for schema changes and duplicate detection
// Dependencies: schema_registry, profiles
// ----------------------------------------------------------------------------

table schema_audit_log {
  auth = false
  
  schema {
    int id
    int? schema_object_id  // FK → schema_registry.id
    text object_name filters=trim
    text action filters=trim  // Enum: created|updated|deprecated|duplicate_flagged
    bool? duplicate_flag
    bool? reviewed_by_admin
    text? resolution_notes
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "schema_object_id", op: "asc"}, {name: "created_at", op: "desc"}]},
    {type: "btree", field: [{name: "action", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 52: registry_queries_log
// ----------------------------------------------------------------------------
// Purpose: Track schema registry search queries
// Dependencies: profiles, schema_registry
// ----------------------------------------------------------------------------

table registry_queries_log {
  auth = false
  
  schema {
    int id
    int user_id  // FK → profiles.id
    text query_text filters=trim  // Search query
    int? matched_object_id  // FK → schema_registry.id (if found match)
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "created_at", op: "desc"}]}
  ]
}

// ============================================================================
// PHASE 13: SYSTEM CONFIGURATION & REFERENCE DATA (Tables 53-57)
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 53: prompt_library
// ----------------------------------------------------------------------------
// Purpose: Voice prompts and instructional text for UI
// Dependencies: translation_languages
// ----------------------------------------------------------------------------

table prompt_library {
  auth = false
  
  schema {
    int id
    text prompt_key filters=trim  // Unique identifier
    text? field_context filters=trim  // Which field this prompt applies to
    json text_prompt_multilingual  // Object: {en: "Enter your name", sw: "Weka jina lako"}
    text? audio_prompt_url filters=trim  // Pre-recorded audio file
    text? voice_actor_tag filters=trim  // e.g., "madame_planet", "professor"
    text? emotion_tone filters=trim  // Enum: humorous|affirming|serious|encouraging
    text? usage_type filters=trim  // Enum: intro|error_check|tip|gamification
    bool is_active
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "prompt_key"}]},
    {type: "btree", field: [{name: "field_context", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 54: validation_rules
// ----------------------------------------------------------------------------
// Purpose: Field validation rules (linked to profile_field_definitions)
// Dependencies: profile_field_definitions
// ----------------------------------------------------------------------------

table validation_rules {
  auth = false
  
  schema {
    int id
    int? field_definition_id  // FK → profile_field_definitions.id
    text? field_name filters=trim  // Alternatively, direct field reference
    bool? requires_audio_confirmation  // Voice confirmation required
    bool? retry_if_unrecognized  // Retry logic
    bool? manual_review_flag  // Needs human review
    json? validation_config  // Object: {min_length, max_length, pattern, etc.}
    timestamp? rule_effective_start_date
    timestamp? rule_expiry_date
    bool? auto_update_flag
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "field_definition_id", op: "asc"}]},
    {type: "btree", field: [{name: "field_name", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 55: ontologies
// ----------------------------------------------------------------------------
// Purpose: Controlled vocabularies (skills, materials, cultural groups, etc.)
// Dependencies: None
// ----------------------------------------------------------------------------

table ontologies {
  auth = false
  
  schema {
    int id
    text ontology_type filters=trim  // Enum: skills|materials|cultural_groups|ethnic_groups|product_categories
    text term filters=trim  // The vocabulary term
    text? term_native  // Term in native language
    text? definition  // Definition/description
    json? synonyms  // Array of alternative terms
    text? parent_term filters=trim  // For hierarchical taxonomies
    bool is_active
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "ontology_type", op: "asc"}, {name: "term", op: "asc"}]},
    {type: "btree", field: [{name: "is_active", op: "desc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 56: sdg_tags
// ----------------------------------------------------------------------------
// Purpose: UN Sustainable Development Goals reference
// Dependencies: None
// ----------------------------------------------------------------------------

table sdg_tags {
  auth = false
  
  schema {
    int id
    int sdg_number  // 1-17 (SDG number)
    text sdg_name filters=trim  // e.g., "No Poverty", "Gender Equality"
    text? sdg_description  // Description
    json? indicator_codes  // Array of specific indicators (e.g., "8.3.1")
    text? sdg_url filters=trim  // Link to UN SDG page
    bool is_active
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "sdg_number"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 57: ip_gi_registry
// ----------------------------------------------------------------------------
// Purpose: Intellectual Property & Geographic Indications reference
// Dependencies: None
// ----------------------------------------------------------------------------

table ip_gi_registry {
  auth = false
  
  schema {
    int id
    text ip_type filters=trim  // Enum: GI|trademark|copyright|other
    text ip_name filters=trim  // Name of IP/GI
    text country filters=trim  // ISO 3166-1 country code
    text? region filters=trim  // More specific location
    text? description  // What this IP protects
    text? registry_reference filters=trim  // Official registry URL/ID
    text? ip_holder_name filters=trim  // Who holds the IP
    json? protected_products  // Array of product types protected
    timestamp? registration_date
    bool is_active
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "country", op: "asc"}, {name: "ip_type", op: "asc"}]},
    {type: "btree", field: [{name: "ip_name", op: "asc"}]}
  ]
}
