-- NEW diagnostic queries, not original submitted code.
-- Expected baseline: 6 units, 8 bookings, 2 unavailability records,
-- 19 named PK/FK/UNIQUE/CHECK constraints (does not count NOT NULL).
SELECT (SELECT count(*) FROM portfolio_mvp.rental_unit) AS units,
       (SELECT count(*) FROM portfolio_mvp.unit_booking) AS bookings,
       (SELECT count(*) FROM portfolio_mvp.unit_unavailability) AS unavailable;
SELECT count(*) AS named_constraints
FROM pg_constraint c JOIN pg_namespace n ON n.oid = c.connamespace
WHERE n.nspname = 'portfolio_mvp' AND c.contype IN ('p','f','u','c');
-- Expected one overlapping pair: TEST-P1-02. Demo 3 is rolled back.
SELECT u.serial_number, a.booking_id AS booking_a, b.booking_id AS booking_b
FROM portfolio_mvp.unit_booking a
JOIN portfolio_mvp.unit_booking b
  ON a.unit_id=b.unit_id AND a.booking_id<b.booking_id
 AND a.start_date<b.end_date AND a.end_date>b.start_date
JOIN portfolio_mvp.rental_unit u ON u.unit_id=a.unit_id;
-- Expected no product mismatches or duration mismatches.
SELECT b.booking_id FROM portfolio_mvp.unit_booking b
JOIN portfolio_mvp.rental_unit u USING (unit_id)
JOIN portfolio_source.order_items i USING (order_item_id)
WHERE i.product_id<>u.product_id OR NOT i.is_rental
   OR b.end_date-b.start_date<>i.rental_days;
