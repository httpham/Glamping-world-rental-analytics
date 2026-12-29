# SQL scripts

## Original documented SQL
The original folder contains the SQL printed in the Milestone 3 and Written Final reports. The six implementation/demo scripts and ten analytical queries have been transcribed with whitespace cleanup and source comments. These are not independent copies of the original Supabase editor files or execution logs. Do not run the historical writes on the course database or any live/shared system. The source may be unavailable and some scripts intentionally raise an error or expose a gap.

## Portable demo (new, synthetic adaptation)
The portfolio_demo folder uses two isolated schemas, a mock source fixture, and remapped synthetic order-line identifiers. It removes the course-only role guard. It is designed for a disposable PostgreSQL database, not an existing application. No historical company records or credentials are bundled.

1. Create an empty local test database in PostgreSQL (for example, use pgAdmin).
2. Run each file individually in this order:
   - 00_mock_source.sql
   - 01_create_tables.sql
   - 02_create_views.sql
   - 03_sample_data.sql
   - 04a_availability.sql
   - 04b_rejected_reason.sql
   - 04c_double_booking.sql
   - 06_verify.sql
3. Expected 04a result: TEST-P1-01 and TEST-P1-04.
4. Expected 04b: CHECK violation SQLSTATE 23514. If the SQL client stops on error, execute ROLLBACK manually before continuing.
5. Expected 04c: an overlapping booking for unit 6 is accepted and displayed; ROLLBACK removes it. Identity values may advance even though the row is rolled back.
6. Expected baseline at verification: 6 units, 8 bookings, 2 unavailable rows, 19 named constraints, one intentional overlapping pair on TEST-P1-02, and no product/duration mismatches.

The synthetic fixture is supplied solely to demonstrate MVP mechanics. It does not recreate full public.company tables, the historical analytics results or the role permission model. No PostgreSQL server was available during packaging; scripts have been reviewed and expected fixture results checked logically, not executed in PostgreSQL. Do not claim runtime validation until you run and verify them.

## Analytics
original/05_business_analytics.sql includes all ten exact reported analytical queries. They require the full historical course data, not the two-table mock fixture. Query 10 requires the team's original MVP as well. Reported results and caveats are in reports/Business_Analysis.md.
