
// ============================================================================
// AEMS - PHASE 6: TRAINING & LEARNING
// ============================================================================
// These tables support LMS, AI coaching, and knowledge base content
// Creation Order: 26-29
// Prerequisites: profiles table must exist
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 26: training_modules
// ----------------------------------------------------------------------------
// Purpose: Store training content (static LMS, AI dynamic, knowledge base)
// Dependencies: None (content repository)
// ----------------------------------------------------------------------------

table training_modules {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Module Identity
    text module_type filters=trim  // Enum: static_lms|ai_dynamic|knowledge_base
    text title filters=trim  // Module title
    text? description  // Overview or learning objectives
    
    // Content
    text? content_url filters=trim  // URL for static content (LMS, videos, PDFs)
    json? ai_prompt_config  // AI configuration for dynamic coaching
    text? craft_name filters=trim  // Related craft/skill domain
    
    // Categorization
    json? target_user_types  // Array: which user types (artisan, advisor, etc.)
    json? language_available  // Array of ISO 639 codes
    json? sdg_tags  // Array of UN SDG alignment tags
    json? unesco_theme  // Array of UNESCO heritage themes
    
    // Accessibility
    bool? audio_enabled_flag  // Audio narration available
    bool? diaspora_relevance_flag  // Relevant to diaspora knowledge exchange
    
    // Status
    text? translation_status  // Enum: draft|in_progress|verified
    bool is_active  // Currently available
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "module_type", op: "asc"}]},
    {type: "btree", field: [{name: "craft_name", op: "asc"}]},
    {type: "btree", field: [{name: "is_active", op: "desc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 27: training_progress
// ----------------------------------------------------------------------------
// Purpose: Track user progress through training modules
// Dependencies: profiles, training_modules
// ----------------------------------------------------------------------------

table training_progress {
  auth = false
  
  schema {
    int id  // Primary key
    
    // User & Module
    int user_id  // FK → profiles.id
    int training_module_id  // FK → training_modules.id
    
    // Progress Tracking
    text progress_status filters=trim  // Enum: not_started|in_progress|completed|revisited
    float? progress_percentage  // 0-100% completion
    int? time_spent_seconds  // Total time spent on module
    
    // Completion
    timestamp? started_at  // When user started module
    timestamp? completed_at  // When user finished module
    int? completion_count  // How many times completed (revisits)
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "progress_status", op: "asc"}]},
    {type: "btree", field: [{name: "training_module_id", op: "asc"}]},
    {type: "unique", field: [{name: "user_id"}, {name: "training_module_id"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 28: training_assessments
// ----------------------------------------------------------------------------
// Purpose: Store quiz scores and self-assessments
// Dependencies: profiles, training_modules
// ----------------------------------------------------------------------------

table training_assessments {
  auth = false
  
  schema {
    int id  // Primary key
    
    // User & Module
    int user_id  // FK → profiles.id
    int training_module_id  // FK → training_modules.id
    
    // Assessment Type
    text assessment_type filters=trim  // Enum: quiz|self_assessment|peer_review|certification_exam
    
    // Scores
    float? quiz_score  // Numeric score (e.g., 85.5)
    float? quiz_max_score  // Maximum possible score (e.g., 100)
    float? percentage_score  // Percentage (0-100)
    bool? passed  // Whether user passed (if threshold exists)
    
    // Self-Assessment
    text? self_assessment_text  // Free-text reflections or self-evaluations
    json? self_ratings  // Object: {skill1: 3, skill2: 4} (1-5 scale)
    
    // AI Feedback
    text? ai_feedback_notes  // AI-generated coaching feedback
    json? improvement_suggestions  // Array of AI suggestions
    
    // Timestamps
    timestamp assessment_date
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "user_id", op: "asc"}, {name: "assessment_date", op: "desc"}]},
    {type: "btree", field: [{name: "training_module_id", op: "asc"}]},
    {type: "btree", field: [{name: "assessment_type", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 29: lesson_topics
// ----------------------------------------------------------------------------
// Purpose: Granular lesson topics for curriculum (max 15 per lesson)
// Dependencies: training_modules
// ----------------------------------------------------------------------------

table lesson_topics {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Module Reference
    int training_module_id  // FK → training_modules.id
    
    // Lesson Structure
    int? lesson_number  // Numeric order within course
    text? lesson_title filters=trim  // Title of learning unit
    
    // Topics
    json topic_list  // Array of topics (max 15) (e.g., ["warp tension", "natural dyes"])
    text? topic_description  // Overview of what topics cover
    
    // Content Link
    text? link_to_full_lesson filters=trim  // URL to complete multimedia lesson
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "training_module_id", op: "asc"}, {name: "lesson_number", op: "asc"}]}
  ]
}
