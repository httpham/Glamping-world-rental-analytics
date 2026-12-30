# Business rules and design review

## Corrected logical ERD
![Corrected ERD](ERD.png)

This relationship-level diagram is a new portfolio rendering, not the originally submitted Chen ERD. It fixes the professor's feedback:
- PRICE_HISTORY belongs to PRODUCTS, not UNIT_UNAVAILABILITY.
- UNIT_UNAVAILABILITY belongs to RENTAL_UNIT only; the product can be found through rental_unit.product_id.
- Both supplier purchase relationships are drawn with endpoints.
- One product may have zero or many rental units; each rental unit has one product.

Endpoint multiplicities are conventional logical ERD notation, not Chen participation labels. Other parent-side minimums use permissive zero where a child is not required by the documented FK. Products may have an optional supplier because supplier_id is nullable; inventory is at most one row per product because product_id is its PK. These are inferred logical relationships from the data dictionary, not a new live catalog inspection.

## Rule coverage
| Rule | Implementation in M3 |
|---|---|
| Valid foreign keys, unique serial, unique order-line/unit pair | Enforced |
| Dates in order; maintenance reasons; allowed conditions; timestamp/condition pairs; open-ended retirement | Enforced |
| Acquired date not in future | Enforced when writing row |
| Calculate booking/operational status | Two views |
| Prevent overlapping bookings or overlapping unavailable periods | Not enforced |
| Require rental eligibility, correct product, quantity limit | Not enforced |
| Consistent dates for every unit on an order line and duration matches rental_days | Not enforced; sample seed calculates duration |
| Prevent bookings during maintenance | Not enforced |
| Retirement permanent; changes to source product/order lines checked | Proposed, not implemented |
| Update last_updated on updates | Not automatic |
| Cancelled orders release unit while keeping history | Not implemented; proposed |
| Overdue returns and unallocated orders | Future exception reports |

## Normalization
rental_unit and unit_unavailability were assessed as 3NF in the submitted report. unit_booking has an acknowledged exception: dates are meant to depend on order_item_id alone, a partial dependency on the composite candidate key (order_item_id, unit_id). A separate order-line schedule would remove repeated dates.

## Governance (proposed, not company policy)
- Fleet Register Owner records equipment received and tagged, compares the register with purchase records quarterly, approves permanent retirement.
- Rental Operations Manager owns booking and return data; counter staff record checkouts and returns; changes to closed records require manager approval.
- Inspection staff record cleaning and repair requirements.
- Named deputy takes ownership if an employee leaves; remove departing employee's access and review access quarterly.
- Least privilege: restrict writes to the appropriate schema. A privilege catalog check was documented; the refused-write demonstration was not performed.
