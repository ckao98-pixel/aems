
// ============================================================================
// AEMS - PHASE 5: SUPPLY CHAIN & TRACEABILITY
// ============================================================================
// These tables track supply chain actors, production steps, and material origins
// Creation Order: 23-25
// Prerequisites: profiles, organizations, products tables must exist
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 23: supply_chain_actors
// ----------------------------------------------------------------------------
// Purpose: Track suppliers, distributors, and other supply chain participants
// Dependencies: profiles, organizations
// ----------------------------------------------------------------------------

table supply_chain_actors {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Actor Identity
    int? user_id  // FK → profiles.id (if individual, nullable)
    int? organization_id  // FK → organizations.id (if organization, nullable)
    text actor_type filters=trim  // Enum: supplier|manufacturer|distributor|retailer|transporter|certifier|other
    text actor_name filters=trim  // Name of actor (individual or organization)
    
    // Contact Information
    text? contact_email filters=trim|lower
    text? contact_phone filters=trim
    text? address  // Physical address
    text country filters=trim  // ISO 3166-1 country code
    text? region filters=trim  // State/province
    
    // Capabilities
    json? capabilities  // Array of services/products provided
    json? certifications  // Array of certifications held
    
    // Verification
    text? verification_status  // Enum: unverified|pending|verified|flagged
    timestamp? verification_date  // When verified
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "actor_type", op: "asc"}]},
    {type: "btree", field: [{name: "country", op: "asc"}]},
    {type: "btree", field: [{name: "verification_status", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 24: supply_chain_steps
// ----------------------------------------------------------------------------
// Purpose: Track production steps with actor linkage for full traceability
// Dependencies: products, supply_chain_actors
// ----------------------------------------------------------------------------

table supply_chain_steps {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Product Reference
    int product_id  // FK → products.id
    
    // Step Details
    int step_order  // Sequence number (1, 2, 3, ...)
    text step_name filters=trim  // Name of step (e.g., "Cotton harvesting", "Dyeing", "Weaving")
    text? step_description  // Detailed description
    
    // Actor & Location
    int? actor_id  // FK → supply_chain_actors.id (who performed this step)
    text? location_name filters=trim  // Where step occurred
    text? location_country filters=trim  // ISO 3166-1 country code
    
    // Timing
    timestamp? start_date  // When step started
    timestamp? end_date  // When step completed
    int? duration_days  // How long step took
    
    // Documentation
    json? documentation_urls  // Array of proof documents (photos, certificates)
    text? notes  // Additional notes
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "product_id", op: "asc"}, {name: "step_order", op: "asc"}]},
    {type: "btree", field: [{name: "actor_id", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 25: material_sources
// ----------------------------------------------------------------------------
// Purpose: Track origin of raw materials used in products
// Dependencies: products
// ----------------------------------------------------------------------------

table material_sources {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Product Reference
    int product_id  // FK → products.id
    
    // Material Details
    text material_name filters=trim  // Name of material (e.g., "Cotton", "Wool", "Clay")
    float? percentage_composition  // % of product by weight/volume
    text? material_type  // Enum: natural|synthetic|recycled|upcycled|hybrid
    
    // Origin
    text? source_country filters=trim  // ISO 3166-1 country code
    text? source_region filters=trim  // More specific location
    text? supplier_name filters=trim  // Who supplied the material
    
    // Sustainability & Certification
    bool? organic_certified  // Organic certification
    bool? fair_trade_certified  // Fair trade certification
    json? certifications  // Array of other certifications
    text? sustainability_notes  // Environmental/social impact notes
    
    // Traceability
    text? batch_number filters=trim  // Material batch number
    timestamp? harvest_production_date  // When material was harvested/produced
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "product_id", op: "asc"}]},
    {type: "btree", field: [{name: "material_name", op: "asc"}]},
    {type: "btree", field: [{name: "source_country", op: "asc"}]}
  ]
}
