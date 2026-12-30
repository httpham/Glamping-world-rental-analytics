# Business analysis — Brief A: Fleet Economics
Reported findings from Group2_Final_Concise.docx, Section 3. Historical data ends August 14, 2026, so 2021 and 2026 are partial years.

| Query | Business question | Reported result |
|---|---|---|
| Q1 | Realized rental revenue by year | $11,668,483.26 total; $2,748,464.93 in 2025 |
| Q2 | Revenue by category | Tents $6,758,356.82 (57.9%); $35.62/unit-day |
| Q3 | Demand growth and cancellations | 233,659 unit-days (2022) to 363,950 (2025); cancelled rental lines 10.1% to 17.8%; 20.9% in partial 2026 |
| Q4 | Seasonality | 56.4% of 2022–2025 unit-days in Dec–Apr |
| Q5 | Fleet and gross acquisition cost | 997 / 1,814 units; $156,718 / $284,507; difference $127,789 |
| Q6 | Utilization proxy | Four rental-only products, combined 13.2% |
| Q7 | Discount by customer type | Lodge 14.1%, restaurant 15.5%, tour operator 14.9%; $922,391.74 below list |
| Q8 | Gross acquisition-cost recovery days | CloudRidge 2-Person Tent 43.1 days ($775.97/$18 per day) |
| Q9 | Supplier cost versus rental price | 31 comparable products averaged +21.0%; 56 rental price records for 56 products |
| Q10 | MVP connection | 6 test units, 8 bookings, 2 products; no actual unit register |

## Definitions and qualifications
- Realized rental revenue = charged unit price × quantity × rental days for paid/completed rental lines.
- Demand = quantity × rental days on non-cancelled rental lines. Unrecorded demand from customers who could not order is unknown.
- Q3 cancellation rate = cancelled rental lines / all rental lines **within the year**, not order-level or channel-level percentages. Cancellation reasons and reorders across channels are not identified.
- Order dates proxy rental start dates, so cross-month rentals are assigned to their order month.
- Fleet benchmarks round each product's daily average and maximum monthly average demand; these are not observed concurrent peaks or actual unit counts. Q5 reports products with demand and cost records (54 products), not all 56 rental products.
- Acquisition estimates use average supplier unit cost since Jan 2025, with all-time fallback in Q5; the original Q8 query uses 2025+ purchases only.
- Q6 uses cumulative purchases through 2025 as a proxy for ownership for four rental-only products. No disposals or detailed unit availability records are available.
- Q7 list-price gap is not guaranteed incremental revenue.
- Q5 gross payback and Q8 gross recovery days exclude labor, maintenance, cleaning, losses and storage; these are not profit measures.
- Source report documents multiple reconciliations, including revenue matching the company's sales view to the cent, but this package does not rerun those checks.

## Recommendations
1. Validate actual inventory before spending; plan for seasonal demand and prioritize tent tracking.
2. Defer expansion of the four rental-only products pending a fleet audit.
3. Review pricing, acquisition cost and discounts; test small changes and monitor demand.
4. Record cancellation reasons; test potential improvements and compare cancellation rates at the same time of year.
5. Register physical units, add overlap prevention, eligibility controls and exception reporting before production.
