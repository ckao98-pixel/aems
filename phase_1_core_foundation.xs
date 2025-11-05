
// ============================================================================
// AEMS - PHASE 1: CORE FOUNDATION TABLES
// ============================================================================
// These tables have NO foreign key dependencies and must be created FIRST
// Creation Order: 1-5
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 1: profiles
// ----------------------------------------------------------------------------
// Purpose: Central user table for ALL user types (artisans, donors, advisors, 
//          buyers, etc.). Uses metadata-driven design with profile_field_definitions
//          controlling which fields are active/required per user type.
// Dependencies: None (base table)
// ----------------------------------------------------------------------------

table profiles {
  auth = true
  
  schema {
    // Primary Key
    int id  // Auto-generated primary key
    
    // Authentication & Login
    email email filters=trim|lower  // Unique login email
    text password_hash  // Bcrypt hashed password (never plain text)
    text? phone_number filters=trim  // Phone with country code (normalized)
    text? login_method_preference  // Enum: biometric|password|pin
    bool? biometric_enabled  // Whether biometric login is active (device-local only)
    bool? two_factor_enabled  // Two-factor authentication flag
    
    // Identity Fields - Native Language
    text name_native filters=trim  // Name in original script (audio + text)
    text? name_english filters=trim  // Translated/transliterated name
    
    // Location & Demographics
    json? language_spoken  // Array of ISO 639 language codes (multi-select)
    text country filters=trim  // ISO 3166-1 country code
    text? region filters=trim  // State/province/region
    text? village filters=trim  // Village/town name (for rural artisans)
    text? ethnic_group filters=trim  // Ethnicity (ontology-backed)
    text? cultural_group filters=trim  // Cultural affiliation (separate from ethnic)
    text? gender  // Enum: male|female|non-binary|prefer_not_to_say
    int? age  // Age in years (or use date_of_birth)
    text? education_level  // Enum: none|primary|secondary|tertiary
    text? economic_bracket  // Enum: low|lower_middle|middle|upper_middle|high
    
    // Biography & Media
    text? biography_native  // Bio in native language (audio + text)
    text? biography_translated  // Bio in English (auto-translated + editable)
    json? profile_images  // Array of profile photo URLs (max 5)
    text? intro_video_url filters=trim  // Optional intro video (hosted externally)
    
    // User Type Taxonomy (Three Categories)
    json? profession  // Array: [artisan, doctor, lawyer, teacher, etc.]
    json? system_role  // Array: [admin, editor, viewer, cooperative_manager, etc.]
    json? professional_role  // Array: [buyer, seller, mentor, volunteer, etc.]
    
    // Professional Links
    text? linkedin_url filters=trim  // LinkedIn profile (for advisors/verification)
    json? social_channels  // Object: {facebook, instagram, tiktok, youtube}
    
    // Consent & Privacy
    bool? consent_public_listing  // Consent to be listed publicly
    bool? consent_data_sharing  // Consent to share data with partners
    
    // Trust & Verification
    float? trust_score  // 0-100 trust/credibility score (calculated field)
    text? verification_status  // Enum: unverified|pending|verified|flagged
    text? admin_status  // Enum: draft|submitted|approved|needs_review
    
    // Timestamps
    timestamp created_at  // Account creation date
    timestamp updated_at  // Last profile update
    timestamp? last_login  // Last login time (for analytics)
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "email"}]},
    {type: "btree", field: [{name: "country", op: "asc"}]},
    {type: "btree", field: [{name: "verification_status", op: "asc"}]},
    {type: "btree", field: [{name: "created_at", op: "desc"}]}
  ]
  
  views = {
    public: {
      hide: ["password_hash", "two_factor_enabled"]
      sort: {created_at: "desc"}
    }
    artisans_only: {
      filter: "profession CONTAINS 'artisan'"
      sort: {trust_score: "desc"}
    }
  }
}

// ----------------------------------------------------------------------------
// TABLE 2: profile_field_definitions
// ----------------------------------------------------------------------------
// Purpose: Metadata configuration controlling which fields in profiles table
//          are active/required for each user type. Enables dynamic form generation.
// Dependencies: None (metadata table)
// ----------------------------------------------------------------------------

table profile_field_definitions {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Field Identity
    text field_name filters=trim  // Matches column name in profiles table
    text user_type filters=trim  // Which user type (artisan, doctor, advisor, etc.)
    
    // Field Behavior
    bool is_active  // Whether field is used for this user type
    bool is_required  // Whether field is mandatory
    int? display_order  // Order in forms
    
    // Field Labels & Examples (Multilingual)
    json? field_label_translated  // Object: {en: "Name", fr: "Nom", sw: "Jina"}
    text? field_description  // Help text explaining the field
    text? example_value_text  // Example in plain text
    text? example_value_audio_url  // Pre-recorded audio example
    
    // Validation
    json? validation_rules  // Object: {min_length: 3, max_length: 100, pattern: "regex"}
    text? error_message_key  // Translation key for error messages
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_type", op: "asc"}, {name: "display_order", op: "asc"}]},
    {type: "btree", field: [{name: "field_name", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 3: organizations
// ----------------------------------------------------------------------------
// Purpose: Cooperatives, associations, companies, NGOs that artisans/users
//          belong to. Many-to-many relationship via organization_members table.
// Dependencies: None (base table)
// ----------------------------------------------------------------------------

table organizations {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Organization Identity
    text organization_name filters=trim  // Official name (unique)
    text organization_type filters=trim  // Enum: cooperative|association|company|government|non_profit|for_profit|development_institution
    
    // Location
    text country filters=trim  // ISO 3166-1 country code
    text? region filters=trim  // State/province
    text? address  // Full physical address
    
    // Contact Information
    email? contact_email filters=trim|lower
    text? contact_phone filters=trim
    text? website_url filters=trim
    
    // Description
    text? description  // Mission, activities, about
    int? founded_year  // Year established
    int? membership_count  // Number of members
    
    // Certifications & Verification
    text? certification_status  // Enum: none|fair_trade|b_corp|organic|other
    text verification_status  // Enum: unverified|pending|verified|flagged
    text? logo_url filters=trim  // Cloud storage URL
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "organization_name"}]},
    {type: "btree", field: [{name: "organization_type", op: "asc"}]},
    {type: "btree", field: [{name: "country", op: "asc"}]},
    {type: "btree", field: [{name: "verification_status", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 4: translation_languages
// ----------------------------------------------------------------------------
// Purpose: Supported languages, dialect tracking, and translation quality status
// Dependencies: None (reference table)
// ----------------------------------------------------------------------------

table translation_languages {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Language Identity
    text language_code filters=trim  // ISO 639 code (e.g., "en", "sw", "fr")
    text language_name_english filters=trim  // English name (e.g., "Swahili")
    text? language_name_native filters=trim  // Native name (e.g., "Kiswahili")
    text? dialect_variant filters=trim  // Dialect if applicable
    text? region_code filters=trim  // Where spoken
    
    // Translation Quality Tracking
    text? translation_quality_status  // Enum: trusted|improving|needs_review
    timestamp? last_model_update_date  // When translation model last updated
    json? untranslatable_concept_log  // Array of concepts that don't translate well
    
    // Support Flags
    bool is_active  // Whether language is currently supported
    bool audio_supported  // Whether audio translation available
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "language_code"}]},
    {type: "btree", field: [{name: "is_active", op: "desc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 5: system_config
// ----------------------------------------------------------------------------
// Purpose: Platform-wide configuration settings (key-value pairs)
// Dependencies: None (configuration table)
// ----------------------------------------------------------------------------

table system_config {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Configuration Key-Value
    text config_key filters=trim  // Unique key (e.g., "default_language", "max_upload_size")
    text? config_value  // Value (can be JSON string for complex values)
    text? config_description  // What this setting controls
    text? config_data_type  // Enum: string|integer|boolean|json|url
    
    // Categorization
    text? config_category filters=trim  // Group settings (e.g., "authentication", "storage", "ai")
    
    // Management
    bool is_active  // Whether setting is currently in use
    bool is_editable  // Whether admins can change via UI
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "config_key"}]},
    {type: "btree", field: [{name: "config_category", op: "asc"}]}
  ]
}
