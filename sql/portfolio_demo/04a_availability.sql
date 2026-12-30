-- Portfolio adaptation: isolated schema names, synthetic order IDs, no campus role.
-- Run only in a fresh disposable PostgreSQL database.
SELECT u.unit_id, u.serial_number
FROM portfolio_mvp.rental_unit AS u
WHERE u.product_id = 1
  AND NOT EXISTS (
    SELECT 1 FROM portfolio_mvp.unit_booking AS b
    WHERE b.unit_id = u.unit_id
      AND b.start_date < DATE '2027-01-15'
      AND b.end_date   > DATE '2027-01-11')
  AND NOT EXISTS (
    SELECT 1 FROM portfolio_mvp.unit_unavailability AS x
    WHERE x.unit_id = u.unit_id
      AND x.start_date < DATE '2027-01-15'
      AND (x.end_date IS NULL OR x.end_date > DATE '2027-01-11'))
ORDER BY u.serial_number;
