# Glamping World — Rental Management & Fleet Analytics
**Texas Christian University | INSC 30823 | Fall 2026 | Group 2**

A team academic case study combining relational database design, PostgreSQL, and supply chain analytics. The goal is to track individual rental units and help management evaluate equipment availability, inventory requirements, utilization and pricing.

## Business challenge
The source database contains 108,399 rental order lines, but does not identify individual units or record actual rental start/return dates. Staff cannot reliably promise a specific piece of equipment or measure its physical use. We designed a minimum viable schema to address this gap and used historical order records for fleet economics.

## Database solution
- 3 new relational tables: rental_unit, unit_booking and unit_unavailability.
- 2 status views and 19 named primary key, foreign key, UNIQUE and CHECK constraints.
- 16 synthetic rows: six physical units, eight bookings and two maintenance records for two rental products.
- Three demonstrations: identify free units, reject an invalid maintenance reason, expose a double-booking gap.
- Ten read-only business analysis queries using the course dataset.

![Corrected logical entity relationship diagram](database-design/ERD.png)

## Reported findings

| Metric | Result | Interpretation |
|---|---:|---|
| Realized rental revenue | $11.67M | June 2021–August 2026, paid/completed orders |
| Demand growth | +55.8% | Unit-days, 2022–2025, excluding cancellations |
| Seasonal demand | 56.4% | December–April, 2022–2025, order-date proxy |
| Tents | 57.9% | Share of realized rental revenue |
| Average-day / busy-month fleet | 997 / 1,814 units | 2025 planning estimates, not observed fleet counts |
| Estimated acquisition cost | $156,718 / $284,507 | Average-day / per-product busy-month benchmark |
| Utilization proxy | 13.2% | Four rental-only products in 2025, cumulative purchases as denominator |
| Supplier cost change | +21.0% | 31 comparable products, 2022 to 2026 |
| Business discount gap | $922,391.74 | List vs charged revenue; not recoverable revenue or profit |

See [business analysis summary](reports/Business_Analysis.md) for assumptions and definitions. These results were reported by our group, not recalculated in this portfolio packaging step.

## My contributions — Jane Pham
- Developed and refined the ERD for the group project, comparing relationships and cardinalities with the source database and business rules.
- Reviewed the database design and implementation limitations.
- Presented the MVP's operational readiness, future improvements, data ownership and permissions.
## Project Documentation

### Database Design

| Document | Description |
|---|---|
| [Entity Relationship Diagram (ERD)](database-design/ERD.png) | Corrected relational database architecture |
| [Data Dictionary](database-design/Data_Dictionary.md) | Table structures, attributes and data types |
| [Business Rules](database-design/Business_Rules.md) | Database requirements and validation rules |

### Original SQL Scripts

| SQL Script | Description |
|---|---|
| [Create Tables](sql/original/01_create_tables.sql) | Three relational tables and 19 constraints |
| [Create Views](sql/original/02_create_views.sql) | Booking and operational status views |
| [Sample Data](sql/original/03_sample_data.sql) | Synthetic test records |
| [Availability Query](sql/original/04a_availability.sql) | Identify available rental units |
| [Constraint Validation](sql/original/04b_rejected_reason.sql) | Demonstrate rejection of invalid data |
| [Double Booking Test](sql/original/04c_double_booking.sql) | Identify current database limitations |
| [Business Analytics](sql/original/05_business_analytics.sql) | Ten SQL queries supporting fleet and pricing decisions |

### Standalone Portfolio Demo

| SQL Script | Description |
|---|---|
| [Mock Source Tables](sql/portfolio_demo/00_mock_source.sql) | Create a synthetic source database |
| [Create Tables](sql/portfolio_demo/01_create_tables.sql) | Establish the rental database structure |
| [Create Views](sql/portfolio_demo/02_create_views.sql) | Calculate rental statuses |
| [Sample Data](sql/portfolio_demo/03_sample_data.sql) | Populate synthetic records |
| [Availability Test](sql/portfolio_demo/04a_availability.sql) | Check equipment availability |
| [Constraint Test](sql/portfolio_demo/04b_rejected_reason.sql) | Test data validation |
| [Double Booking Test](sql/portfolio_demo/04c_double_booking.sql) | Demonstrate overlapping reservations |
| [Data Verification](sql/portfolio_demo/06_verify.sql) | Check record counts and data consistency |

### Business Analysis & Presentation

| Document | Description |
|---|---|
| [Business Analysis Report](reports/Business_Analysis.md) | Key findings, calculations, assumptions and recommendations |
| [Presentation Summary](reports/Presentation_Summary.md) | Executive-level project overview |

### Additional Documentation

- [SQL Setup and Execution Instructions](sql/README.md)
- [Project Sources and Limitations](SOURCES.md)
This is a five-person team project, not individual authorship of all SQL. Claude and ChatGPT assisted with development, documentation and review; the submitted reports describe team approval/review and note pending verification of certain items.

## Repository guide
- [Database design](database-design/Business_Rules.md) — corrected ERD, data dictionary and business rules.
- [Source SQL and reproduction instructions](sql/README.md) — original reported scripts and a standalone synthetic adaptation.
- [Business analysis](reports/Business_Analysis.md) — ten questions, findings, recommendations and assumptions.
- [Presentation summary](reports/Presentation_Summary.md) — concise, portfolio-friendly summary of the final deck.
- [Provenance](SOURCES.md) — original material, adaptations, missing items and release checklist.

## Run the local demo
Use a new disposable PostgreSQL database and the numbered scripts in sql/portfolio_demo. No Supabase credentials or original company data are needed. The portable fixture demonstrates only the MVP; it is not the source dataset for the ten historical analytics queries. See sql/README.md for expected demo outputs and safe run order.

## Limitations & next steps
The MVP can query availability but cannot yet automatically prevent double booking, enforce correct product/quantity/eligibility, or release reservations when orders are cancelled. Register real rental equipment, resolve overlaps, implement stronger constraints, and build daily exception reports before deployment. The company must validate fleet counts and cancellation causes and test pricing changes.

**Publication note:** This is a private portfolio preparation copy. Confirm course and teammate permission before publishing. Original SQL contains source schema identifiers and order-line references. For a public repository, only include approved material; the portfolio_demo folder substitutes synthetic identifiers.
