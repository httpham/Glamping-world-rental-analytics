-- Portfolio adaptation: isolated schema names, synthetic order IDs, no campus role.
-- Run only in a fresh disposable PostgreSQL database.
BEGIN;
CREATE VIEW portfolio_mvp.v_unit_booking_status AS
SELECT b.booking_id, b.order_item_id, b.unit_id, b.start_date, b.end_date,
       CASE
         WHEN b.returned_at IS NOT NULL THEN 'returned'
         WHEN b.checkout_at IS NOT NULL THEN 'checked_out'


         ELSE 'reserved'
       END AS booking_status
FROM portfolio_mvp.unit_booking AS b;

CREATE VIEW portfolio_mvp.v_rental_unit_status AS
SELECT u.unit_id, u.product_id, u.serial_number,
       CASE
         WHEN EXISTS (SELECT 1 FROM portfolio_mvp.unit_unavailability AS x
                       WHERE x.unit_id = u.unit_id
                         AND x.reason = 'retired')
            THEN 'retired'
         WHEN EXISTS (SELECT 1 FROM portfolio_mvp.unit_unavailability AS x
                       WHERE x.unit_id = u.unit_id
                         AND x.start_date <= CURRENT_DATE
                         AND (x.end_date IS NULL OR x.end_date > CURRENT_DATE))
            THEN 'unavailable'
         ELSE 'available'
       END AS unit_status
FROM portfolio_mvp.rental_unit AS u;

SELECT current_user AS active_role, viewname, viewowner
FROM pg_views
WHERE schemaname = 'portfolio_mvp'
ORDER BY viewname;
COMMIT;
