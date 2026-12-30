# Data dictionary
Based on Milestones 2 and 3. The implemented MVP is authoritative for physical storage.

## New tables
| Table | Column | PostgreSQL type | Required? | Meaning / constraints |
|---|---|---|---|---|
| rental_unit | unit_id | bigint identity | Yes | PK |
| rental_unit | product_id | bigint | Yes | FK products.product_id |
| rental_unit | serial_number | text | Yes | Unique physical asset identifier |
| rental_unit | acquired_date | date | No | Cannot be in the future |
| rental_unit | last_updated | timestamptz | Yes | Defaults to now() on insert only |
| unit_booking | booking_id | bigint identity | Yes | PK |
| unit_booking | order_item_id | bigint | Yes | FK order_items.order_item_id |
| unit_booking | unit_id | bigint | Yes | FK rental_unit.unit_id; unique pair with order_item_id |
| unit_booking | start_date | date | Yes | Inclusive start |
| unit_booking | end_date | date | Yes | Exclusive end; later than start |
| unit_booking | checkout_at | timestamptz | No | Actual checkout; paired with checkout_condition |
| unit_booking | returned_at | timestamptz | No | Actual return; requires checkout; cannot precede checkout |
| unit_booking | checkout_condition | text | No | good, needs_cleaning, damaged |
| unit_booking | return_condition | text | No | good, needs_cleaning, damaged |
| unit_unavailability | unavailability_id | bigint identity | Yes | PK |
| unit_unavailability | unit_id | bigint | Yes | FK rental_unit.unit_id |
| unit_unavailability | reason | text | Yes | cleaning, repair, retired |
| unit_unavailability | start_date | date | Yes | Inclusive start |
| unit_unavailability | end_date | date | No | Exclusive end; NULL = open-ended; retirement must be NULL |
| unit_unavailability | notes | text | No | Explanation |

## Derived attributes (views, not stored columns)
- v_unit_booking_status.booking_status: returned if returned_at exists, checked_out if checkout_at exists, otherwise reserved.
- v_rental_unit_status.unit_status: retired if any retirement record exists, unavailable if currently within an out-of-service period, available otherwise. Operational status does NOT mean the unit is free for specific booking dates.
- unit_booking.end_date is stored in the implemented MVP. The seed script derives it using start_date + rental_days; a constraint does not maintain this relationship.

## Existing source tables (summary from M2)
| Table | Primary key | Other documented attributes |
|---|---|---|
| customers | customer_id (bigint) | full_name, email, phone, customer_type, city, country, created_at |
| suppliers | supplier_id (bigint) | name, contact_email, country, lead_time_days, created_at |
| products | product_id (bigint) | sku, name, category, for_sale, for_rent, sale_price, rental_price_day, reorder_threshold, supplier_id (nullable FK), created_at |
| orders | order_id (bigint) | customer_id (FK), order_date, channel, status, payment_method, total_amount |
| order_items | order_item_id (bigint) | order_id (FK), product_id (FK), quantity, unit_price, is_rental, rental_days |
| supplier_purchases | purchase_id (bigint) | supplier_id (FK), product_id (FK), purchase_date, quantity, unit_cost, invoice_paid |
| price_history | price_id (bigint) | product_id (FK), price_type, unit_price, valid_from, valid_to |
| inventory | product_id (bigint, FK) | quantity_on_hand, last_updated |

The original source tables were read-only for the team. The standalone mock source is deliberately a minimal two-table fixture, not a copy of the company schema.
