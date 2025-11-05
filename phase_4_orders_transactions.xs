
// ============================================================================
// AEMS - PHASE 4: ORDERS & TRANSACTIONS
// ============================================================================
// These tables handle e-commerce orders, payments, commissions, and refunds
// Creation Order: 18-22
// Prerequisites: profiles, organizations, products tables must exist
// ============================================================================

// ----------------------------------------------------------------------------
// TABLE 18: orders
// ----------------------------------------------------------------------------
// Purpose: Customer purchase orders (can contain products from multiple artisans)
// Dependencies: profiles, organizations
// ----------------------------------------------------------------------------

table orders {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Buyer Information
    int buyer_user_id  // FK → profiles.id (who placed order)
    int? buyer_organization_id  // FK → organizations.id (if org buyer)
    
    // Order Identity
    text order_number filters=trim  // Human-readable (e.g., "ORD-2025-00123")
    
    // Order Status & Payment
    text order_status filters=trim  // Enum: pending|confirmed|processing|shipped|delivered|cancelled|refunded
    text payment_status filters=trim  // Enum: pending|completed|failed|refunded
    text? payment_method filters=trim  // Enum: credit_card|paypal|stripe|mobile_money|bank_transfer|cash_on_delivery
    
    // Amounts
    float total_amount  // Total order value (sum of items)
    text currency filters=trim  // ISO 4217 currency code (default: USD)
    
    // Shipping & Billing
    json shipping_address  // Object: {street, city, region, postal_code, country}
    json? billing_address  // Object: {street, city, region, postal_code, country}
    text? shipping_method filters=trim  // Enum: standard|express|international|pickup
    text? tracking_number filters=trim  // Shipment tracking
    
    // Dates
    timestamp order_date  // When order placed
    timestamp? shipped_date  // When shipped
    timestamp? delivered_date  // When delivered
    
    // Notes
    text? buyer_notes  // Special instructions from customer
    text? admin_notes  // Internal notes (staff use)
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "unique", field: [{name: "order_number"}]},
    {type: "btree", field: [{name: "buyer_user_id", op: "asc"}, {name: "order_date", op: "desc"}]},
    {type: "btree", field: [{name: "order_status", op: "asc"}]},
    {type: "btree", field: [{name: "payment_status", op: "asc"}]}
  ]
  
  views = {
    pending_orders: {
      filter: "order_status IN ('pending', 'confirmed', 'processing')"
      sort: {order_date: "desc"}
    }
  }
}

// ----------------------------------------------------------------------------
// TABLE 19: order_items
// ----------------------------------------------------------------------------
// Purpose: Junction table linking orders to products with quantity/pricing
// Dependencies: orders, products, profiles
// ----------------------------------------------------------------------------

table order_items {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Relationships
    int order_id  // FK → orders.id
    int product_id  // FK → products.id
    int artisan_id  // FK → profiles.id (who made it)
    
    // Quantity & Pricing
    int quantity  // Number of units (min: 1)
    float unit_price  // Price per unit at time of order (historical)
    float subtotal  // quantity × unit_price (calculated)
    text currency filters=trim  // ISO 4217 currency code
    
    // Commission Tracking
    float? commission_rate  // Platform commission % (e.g., 0.15 for 15%)
    float? commission_amount  // Actual commission in currency
    float? artisan_payout_amount  // What artisan receives (subtotal - commission)
    text? payout_status  // Enum: pending|scheduled|completed|failed
    
    // Refund Tracking
    bool? refund_requested  // Buyer wants refund
    text? refund_status  // Enum: none|requested|approved|completed
    
    // Timestamps
    timestamp created_at
    timestamp updated_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "order_id", op: "asc"}]},
    {type: "btree", field: [{name: "product_id", op: "asc"}]},
    {type: "btree", field: [{name: "artisan_id", op: "asc"}, {name: "payout_status", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 20: payments
// ----------------------------------------------------------------------------
// Purpose: Track ALL financial transactions (orders, commissions, royalties, etc.)
// Dependencies: profiles, orders
// ----------------------------------------------------------------------------

table payments {
  auth = false
  
  schema {
    int id  // Primary key
    
    // Parties Involved
    int payer_user_id  // FK → profiles.id (who pays)
    int? payee_user_id  // FK → profiles.id (who receives, nullable)
    int? order_id  // FK → orders.id (if order payment, nullable)
    
    // Payment Details
    text payment_type filters=trim  // Enum: order_payment|commission|royalty|interest|service_fee|refund
    text payment_status filters=trim  // Enum: pending|completed|failed|refunded
    float amount  // Payment amount (positive value)
    text currency filters=trim  // ISO 4217 currency code
    
    // Payment Method
    text? payment_method filters=trim  // Enum: credit_card|paypal|stripe|mobile_money|bank_transfer|platform_credit
    text? payment_gateway filters=trim  // Gateway used (e.g., "Stripe", "PayPal")
    text? transaction_reference filters=trim  // External transaction ID from gateway
    float? gateway_fee  // Fee charged by payment gateway (cost tracking)
    
    // Description & Scheduling
    text? description  // Human-readable description
    timestamp? scheduled_date  // When payment scheduled (for future payments)
    
    // Timestamps
    timestamp created_at  // Payment initiated
    timestamp? completed_at  // Payment completed successfully
    text? failed_reason  // Why payment failed (error message)
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "payer_user_id", op: "asc"}, {name: "created_at", op: "desc"}]},
    {type: "btree", field: [{name: "payee_user_id", op: "asc"}, {name: "created_at", op: "desc"}]},
    {type: "btree", field: [{name: "payment_type", op: "asc"}]},
    {type: "btree", field: [{name: "payment_status", op: "asc"}]},
    {type: "btree", field: [{name: "order_id", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 21: commissions
// ----------------------------------------------------------------------------
// Purpose: Calculate and track platform commissions on sales
// Dependencies: order_items, profiles, payments
// ----------------------------------------------------------------------------

table commissions {
  auth = false
  
  schema {
    int id  // Primary key
    
    // References
    int order_item_id  // FK → order_items.id (which sale)
    int artisan_id  // FK → profiles.id (who earned)
    int? payment_id  // FK → payments.id (if paid, nullable)
    
    // Commission Calculation
    float commission_rate  // % commission (e.g., 0.15 for 15%)
    float commission_amount  // Amount in currency (calculated)
    text currency filters=trim  // ISO 4217 currency code
    
    // Status
    text status filters=trim  // Enum: pending|calculated|paid|disputed
    
    // Timestamps
    timestamp created_at  // Commission calculated
    timestamp? paid_at  // When paid to platform
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "order_item_id", op: "asc"}]},
    {type: "btree", field: [{name: "artisan_id", op: "asc"}, {name: "status", op: "asc"}]},
    {type: "btree", field: [{name: "status", op: "asc"}]}
  ]
}

// ----------------------------------------------------------------------------
// TABLE 22: refunds
// ----------------------------------------------------------------------------
// Purpose: Handle return/refund requests and processing
// Dependencies: orders, order_items, profiles, payments
// ----------------------------------------------------------------------------

table refunds {
  auth = false
  
  schema {
    int id  // Primary key
    
    // References
    int order_id  // FK → orders.id
    int? order_item_id  // FK → order_items.id (if partial refund, nullable)
    int buyer_user_id  // FK → profiles.id (who requests)
    int? payment_id  // FK → payments.id (refund payment, nullable)
    
    // Refund Reason
    text refund_reason filters=trim  // Enum: defective|not_as_described|damaged_shipping|wrong_item|changed_mind|other
    text? refund_reason_detail  // Additional explanation (customer note)
    
    // Refund Amount
    float refund_amount  // Amount to refund (can be partial)
    text currency filters=trim  // ISO 4217 currency code
    
    // Status & Workflow
    text status filters=trim  // Enum: requested|under_review|approved|rejected|completed
    timestamp requested_date  // When requested
    timestamp? approved_date  // When approved
    timestamp? completed_date  // When refund processed
    
    // Review
    int? reviewer_user_id  // FK → profiles.id (admin/moderator who reviewed)
    text? reviewer_notes  // Internal notes (for staff)
    
    // Timestamps
    timestamp created_at
  }
  
  index = [
    {type: "primary", field: [{name: "id"}]},
    {type: "btree", field: [{name: "order_id", op: "asc"}]},
    {type: "btree", field: [{name: "buyer_user_id", op: "asc"}, {name: "requested_date", op: "desc"}]},
    {type: "btree", field: [{name: "status", op: "asc"}]},
    {type: "btree", field: [{name: "refund_reason", op: "asc"}]}
  ]
}
