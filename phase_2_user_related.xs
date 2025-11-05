
// ============================================================================
// AEMS - PHASE 2: USER-RELATED TABLES
// ============================================================================
// These tables depend on profiles table
// Creation Order: 6-11
// Prerequisites: profiles, organizations tables must exist
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 6: consent_logs
// ----------------------------------------------------------------------------
// Purpose: Tracks granular user consent for data usage, sharing, campaigns, etc.
//          Audit log with versioning for GDPR/privacy compliance.
// Dependencies: profiles
// ----------------------------------------------------------------------------

table consent_logs {
  auth = false
  
  schema {
    int id  // Primary key
    
    // User Reference
    int user_id  // FK → profiles.id (who gave consent)
    
    // Consent Details
    text consent_type filters=trim  // Enum: privacy|campaign|data_sharing|ip_rights|video_use|social_auto_post
    bool consent_granted  // True if granted, False if revoked
    timestamp consent_date  // When consent given/revoked
    text? consent_context  // What triggered this (e.g., "Product submission")
    text consent_version filters=trim  // Version of consent terms (e.g., "v1.2")
    
    // Expiry & Renewal
    timestamp? expiry_date  // When consent expires (if applicable)
    bool? renewal_required  // Needs periodic renewal
    
    // Audit Information
    text? ip_address filters=trim  // IP when consent given
    text? device_info  // Device/browser used
    
    // Timestamps
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "consent_date", op: "desc"}]},
    {type: "btree", field: [{name: "consent_type", op: "asc"}]},
    {type: "btree", field: [{name: "expiry_date", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 7: artisan_skills
// ----------------------------------------------------------------------------
// Purpose: Track multiple skills per artisan with proficiency levels
// Dependencies: profiles
// ----------------------------------------------------------------------------

table artisan_skills {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Artisan Reference
    int user_id  // FK → profiles.id (artisan)
    
    // Skill Details
    text skill_name filters=trim  // Name of craft skill (e.g., "weaving", "pottery")
    text proficiency_level filters=trim  // Enum: beginner|intermediate|advanced|master
    int? years_experience  // Years practicing this skill
    bool? is_primary  // Primary income-generating skill
    
    // Verification
    int? verified_by  // FK → profiles.id (verifier: peer or expert)
    timestamp? verification_date  // When verified
    text? certification_url filters=trim  // Link to certificate/credential
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "is_primary", op: "desc"}]},
    {type: "btree", field: [{name: "skill_name", op: "asc"}]},
    {type: "btree", field: [{name: "proficiency_level", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 8: artisan_interview_sessions
// ----------------------------------------------------------------------------
// Purpose: Store metadata about artisan interview recordings (audio/video)
// Dependencies: profiles
// ----------------------------------------------------------------------------

table artisan_interview_sessions {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Artisan Reference
    int user_id  // FK → profiles.id (artisan being interviewed)
    
    // Interview Metadata
    text session_type filters=trim  // Enum: initial|follow_up|product_specific
    text language_used filters=trim  // ISO 639 language code
    json? topics_covered  // Array of topic tags (e.g., ["heritage", "process"])
    json? topics_missing  // Gaps detected by AI (triggers follow-up)
    
    // Media Files
    text? audio_file_url filters=trim  // Cloud storage URL
    text? video_file_url filters=trim  // Cloud storage URL
    
    // Transcription & AI Processing
    text? transcript_text_native  // Full transcript in native language
    text? transcript_text_english  // Translated transcript
    text? ai_summary  // AI-generated summary
    json? summary_keywords  // Extracted keywords for search
    
    // Interviewer
    text interviewer_type filters=trim  // Enum: ai_avatar|human|self_recorded
    text? interviewer_avatar_id filters=trim  // Which avatar (e.g., "madame_planet")
    
    // Follow-up Logic
    bool? follow_up_triggered  // AI detected gaps
    timestamp? follow_up_sent_date  // When follow-up email sent
    
    // Duration & Status
    int? interview_duration_seconds  // Length of interview
    text status filters=trim  // Enum: in_progress|completed|reviewed|published
    
    // Timestamps
    timestamp created_at
    timestamp? completed_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "created_at", op: "desc"}]},
    {type: "btree", field: [{name: "status", op: "asc"}]},
    {type: "btree", field: [{name: "session_type", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 9: interview_topic_segments
// ----------------------------------------------------------------------------
// Purpose: Link interview timestamps to specific topics (for efficient parsing)
// Dependencies: artisan_interview_sessions
// ----------------------------------------------------------------------------

table interview_topic_segments {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Interview Reference
    int interview_id  // FK → artisan_interview_sessions.id
    
    // Segment Details
    text topic_name filters=trim  // Topic discussed (e.g., "raw materials")
    int start_timestamp_seconds  // Start time in recording (for seeking)
    int end_timestamp_seconds  // End time in recording
    text? transcript_excerpt  // What was said in this segment
    float? importance_score  // 0-1, how important this segment is (for highlights)
    
    // Timestamps
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "interview_id", op: "asc"}, {name: "start_timestamp_seconds", op: "asc"}]},
    {type: "btree", field: [{name: "topic_name", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 10: artisan_media_gallery
// ----------------------------------------------------------------------------
// Purpose: Store artisan's media (community images, product photos, process videos)
// Dependencies: profiles
// ----------------------------------------------------------------------------

table artisan_media_gallery {
  auth = false
  
  schema {
    int id  // Primary key
    
    // User Reference
    int user_id  // FK → profiles.id (artisan)
    
    // Media Type & Category
    text media_type filters=trim  // Enum: image|video|audio
    text media_category filters=trim  // Enum: profile|community|product|process|heritage
    
    // Media Files
    text media_url filters=trim  // Cloud storage URL (public or signed)
    text? thumbnail_url filters=trim  // Preview image (for videos)
    
    // Captions & Descriptions
    text? caption_native  // Caption in native language
    text? caption_translated  // Translated caption
    text? alt_text  // Accessibility description (screen readers)
    
    // File Metadata
    int? file_size_bytes  // File size (storage tracking)
    int? width_pixels  // Image/video width (display)
    int? height_pixels  // Image/video height (display)
    int? duration_seconds  // For audio/video (playback length)
    
    // Visibility & Consent
    bool is_public  // Visible publicly
    bool? consent_for_social  // Can be used in social posts
    
    // Timestamps
    timestamp uploaded_at
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "uploaded_at", op: "desc"}]},
    {type: "btree", field: [{name: "media_category", op: "asc"}]},
    {type: "btree", field: [{name: "is_public", op: "desc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 11: organization_members
// ----------------------------------------------------------------------------
// Purpose: Junction table linking users to organizations (many-to-many)
// Dependencies: profiles, organizations
// ----------------------------------------------------------------------------

table organization_members {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Relationships
    int organization_id  // FK → organizations.id
    int user_id  // FK → profiles.id
    
    // Membership Details
    text? role_in_org filters=trim  // Enum: member|leader|coordinator|treasurer|president|secretary
    timestamp joined_date  // When joined organization
    timestamp? left_date  // When left (null if active)
    bool is_active  // Currently active member
    
    // Membership Type & Rights
    text? membership_type filters=trim  // Enum: full|associate|honorary
    bool? voting_rights  // Can vote in org decisions
    bool? dues_paid_current  // Membership dues up to date (for cooperatives)
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "organization_id", op: "asc"}, {name: "is_active", op: "desc"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}]},
    {type: "unique", field: [{name: "organization_id"}, {name: "user_id"}]}
  ]
}
