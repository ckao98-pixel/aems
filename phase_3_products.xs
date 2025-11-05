
// ============================================================================
// AEMS - PHASE 3: PRODUCT FOUNDATION TABLES
// ============================================================================
// These tables define products and Digital Product Passports
// Creation Order: 12-17
// Prerequisites: profiles, organizations tables must exist
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 12: products
// ----------------------------------------------------------------------------
// Purpose: Core product catalog with DPP linkage
// Dependencies: profiles, organizations
// ----------------------------------------------------------------------------

table products {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Ownership
    int artisan_id  // FK → profiles.id (who created it)
    int? organization_id  // FK → organizations.id (if org-owned)
    int? dpp_id  // FK → product_dpp.id (1:1 relationship, nullable initially)
    
    // Product Identity
    text product_name_native filters=trim  // Name in original language
    text product_name_english filters=trim  // Translated name
    text? sku filters=trim  // Stock Keeping Unit (internal code)
    text? gs1_gtin filters=trim  // Global Trade Item Number (for DPP)
    
    // Description
    text description_native  // Detailed description (native language)
    text description_translated  // Translated for international markets
    
    // Classification
    text category filters=trim  // Product category (from taxonomy)
    text? subcategory filters=trim  // More specific category (nested)
    
    // Batch vs. Unique
    bool? is_batch_product  // DPP applies to batch vs. unique item
    
    // Pricing
    float? price_base  // Base price (artisan sets)
    text? price_currency filters=trim  // ISO 4217 currency code (default: USD)
    
    // Physical Attributes
    json? dimensions_cm  // Object: {length, width, height}
    int? weight_grams  // Weight (for shipping calculations)
    int? production_time_days  // How long to make (lead time)
    
    // Market Readiness
    bool market_ready_flag  // Ready for sale
    text? self_rated_quality  // Enum: needs_work|good|excellent|premium
    float? ai_quality_score  // 0-100 AI evaluation (calculated)
    bool? logistics_ready_flag  // Shipping info complete
    text? refund_policy  // Enum: no_refunds|7_days|14_days|30_days|custom
    
    // Status & Admin
    text status filters=trim  // Enum: draft|submitted|approved|published|archived
    text? admin_notes  // Internal notes (for moderation)
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
    timestamp? published_at  // When made public
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "artisan_id", op: "asc"}, {name: "created_at", op: "desc"}]},
    {type: "btree", field: [{name: "category", op: "asc"}]},
    {type: "btree", field: [{name: "status", op: "asc"}]},
    {type: "btree", field: [{name: "market_ready_flag", op: "desc"}]},
    {type: "btree", field: [{name: "gs1_gtin", op: "asc"}]}
  ]
  
  views = {
    published: {
      filter: "status = 'published' AND market_ready_flag = true"
      sort: {published_at: "desc"}
    }
  }
}

// ----------------------------------------------------------------------------
// TABLE 13: product_dpp
// ----------------------------------------------------------------------------
// Purpose: EU-compliant Digital Product Passport with full traceability
// Dependencies: products (1:1 relationship)
// ----------------------------------------------------------------------------

table product_dpp {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Product Reference
    int product_id  // FK → products.id (1:1 relationship)
    
    // === MATERIAL COMPOSITION ===
    json? material_composition  // Array: [{material, percentage, source}]
    json? material_origin_countries  // Array of ISO country codes
    
    // === PRODUCTION ===
    text? production_method  // How product is made
    text production_site_country filters=trim  // Country of final assembly
    json? sustainability_tags  // Array: eco/circular/ethical tags
    
    // === CIRCULARITY & USE ===
    text? use_instructions  // How to use product safely
    text? disposal_guidance  // How to dispose/recycle
    text? recyclability  // Material recyclability statement
    text? packaging_description  // Packaging materials used
    
    // === REPAIRABILITY ===
    float? repairability_score  // 0-100 repairability rating
    text? repair_docs_url filters=trim  // Link to repair manuals
    bool? spare_parts_available  // Spare parts available flag
    
    // === ENVIRONMENTAL PERFORMANCE ===
    float? carbon_footprint_value  // kg CO2e
    text? carbon_footprint_method  // Calculation methodology
    text? energy_efficiency_class  // Enum: A+++ to G
    bool? hazardous_substance_flag  // Contains hazardous materials
    
    // === COMPLIANCE & CERTIFICATIONS ===
    json? certifications  // Array: [Fair Trade, Organic, B Corp, etc.]
    json? social_compliance_tags  // Array: [SA8000, Fair Labor, etc.]
    
    // === TRACEABILITY ===
    json? supply_chain_traceability_json  // Detailed actor/step lineage
    text? batch_or_lot_number filters=trim  // Batch/lot identifier
    
    // === IDENTIFIERS ===
    text? qr_code_url filters=trim  // URL linked via QR code
    text? product_passport_url filters=trim  // Public DPP endpoint
    text? blockchain_or_registry_id filters=trim  // Decentralized registry reference
    
    // === VERSION CONTROL ===
    text dpp_version_number filters=trim  // Current version (e.g., "1.0")
    timestamp dpp_last_updated  // Last modification
    text? audit_log_reference filters=trim  // Audit record reference
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "product_id"}]},
    {type: "btree", field: [{name: "production_site_country", op: "asc"}]},
    {type: "btree", field: [{name: "batch_or_lot_number", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 14: dpp_economic_operators
// ----------------------------------------------------------------------------
// Purpose: Track manufacturer/importer/distributor info per jurisdiction
// Dependencies: product_dpp
// ----------------------------------------------------------------------------

table dpp_economic_operators {
  auth = false
  
  schema {
    int id  // Primary key
    
    // DPP Reference
    int dpp_id  // FK → product_dpp.id
    
    // Jurisdiction
    text jurisdiction_code filters=trim  // ISO 3166-1 or union code (EU, BRICS, ASEAN, etc.)
    text role filters=trim  // Enum: manufacturer|authorised_representative|importer|distributor|dealer|fulfilment_service_provider
    
    // Entity Information
    text name filters=trim  // Legal entity name
    text address  // Full postal address
    email? email filters=trim|lower  // Contact email
    text? phone filters=trim  // Contact phone with country code
    
    // Identifiers
    text? identifier_type filters=trim  // Enum: GS1_GLN|EORI|VAT|LEI|TAX_ID|OTHER
    text? identifier_value filters=trim  // Actual identifier number
    text? registry_reference filters=trim  // URL to official registry
    
    // Validity Period
    timestamp effective_from  // Valid from date
    timestamp? effective_to  // Valid until (null if ongoing)
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "dpp_id", op: "asc"}]},
    {type: "btree", field: [{name: "jurisdiction_code", op: "asc"}]},
    {type: "btree", field: [{name: "role", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 15: product_images
// ----------------------------------------------------------------------------
// Purpose: Product photo gallery (max 6 images per product)
// Dependencies: products
// ----------------------------------------------------------------------------

table product_images {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Product Reference
    int product_id  // FK → products.id
    
    // Image Files
    text image_url filters=trim  // Cloud storage URL (full resolution)
    text? thumbnail_url filters=trim  // Thumbnail version (fast loading)
    text? alt_text  // Accessibility description (screen readers)
    
    // Display
    int? display_order  // Order in gallery (1, 2, 3, ...)
    bool? is_primary  // Main product image (default: first uploaded)
    
    // Timestamps
    timestamp uploaded_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "product_id", op: "asc"}, {name: "display_order", op: "asc"}]},
    {type: "btree", field: [{name: "is_primary", op: "desc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 16: product_batches
// ----------------------------------------------------------------------------
// Purpose: Track production batches when DPP applies to multiple units
// Dependencies: products
// ----------------------------------------------------------------------------

table product_batches {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Product Reference
    int product_id  // FK → products.id
    
    // Batch Identity
    text batch_number filters=trim  // Batch identifier (unique per product)
    timestamp production_date  // When batch produced
    
    // Quantities
    int quantity_produced  // Total units in batch
    int? quantity_remaining  // Units not yet sold (updated on sale)
    
    // DPP Application
    bool dpp_applies  // Same DPP for whole batch (default: true)
    bool? qr_code_unique  // Each unit has unique QR (default: false)
    
    // Notes
    text? batch_specific_notes  // Quality info, variations, etc.
    
    // Timestamps
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "product_id", op: "asc"}, {name: "production_date", op: "desc"}]},
    {type: "unique", field: [{name: "product_id"}, {name: "batch_number"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 17: inventory
// ----------------------------------------------------------------------------
// Purpose: Track stock levels per product/batch across locations
// Dependencies: products, product_batches
// ----------------------------------------------------------------------------

table inventory {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Product Reference
    int product_id  // FK → products.id
    int? batch_id  // FK → product_batches.id (if batch tracked)
    
    // Location
    text location_type filters=trim  // Enum: warehouse|cooperative|artisan_home|distributor
    text? location_name filters=trim  // Specific location (e.g., "Colombo Warehouse")
    
    // Stock Quantities
    int quantity_available  // Available for sale (current stock)
    int? quantity_reserved  // In carts but not purchased (pending orders)
    int? quantity_sold  // Historical sales from this stock (analytics)
    
    // Reordering Logic
    int? reorder_threshold  // Alert when below this number
    int? reorder_quantity  // How many to produce/reorder
    timestamp? last_restocked_date  // Last time stock was added
    
    // Timestamps
    timestamp last_updated
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "product_id", op: "asc"}]},
    {type: "btree", field: [{name: "location_type", op: "asc"}]},
    {type: "btree", field: [{name: "quantity_available", op: "desc"}]}
  ]
  
  views = {
    low_stock: {
      filter: "quantity_available <= reorder_threshold"
      sort: {quantity_available: "asc"}
    }
  }
}
