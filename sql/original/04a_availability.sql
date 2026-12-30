-- Source: Milestone 3 final report, SQL as documented (formatting only).
-- Historical university database context; do not run against a live/shared system.
SELECT u.unit_id, u.serial_number
FROM team_074_2.rental_unit AS u
WHERE u.product_id = 1
  AND NOT EXISTS (
    SELECT 1 FROM team_074_2.unit_booking AS b
    WHERE b.unit_id = u.unit_id
      AND b.start_date < DATE '2027-01-15'
      AND b.end_date   > DATE '2027-01-11')
  AND NOT EXISTS (
    SELECT 1 FROM team_074_2.unit_unavailability AS x
    WHERE x.unit_id = u.unit_id
      AND x.start_date < DATE '2027-01-15'
      AND (x.end_date IS NULL OR x.end_date > DATE '2027-01-11'))
ORDER BY u.serial_number;
