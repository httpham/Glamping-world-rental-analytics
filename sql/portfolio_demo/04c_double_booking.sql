-- Portfolio adaptation: isolated schema names, synthetic order IDs, no campus role.
-- Run only in a fresh disposable PostgreSQL database.
BEGIN;
INSERT INTO portfolio_mvp.unit_booking (order_item_id, unit_id, start_date, end_date)
VALUES (108, 6, DATE '2027-01-13', DATE '2027-01-16');

SELECT current_user AS active_role, booking_id, order_item_id, unit_id,
       start_date, end_date
FROM portfolio_mvp.unit_booking
WHERE unit_id = 6
ORDER BY start_date;

ROLLBACK;
