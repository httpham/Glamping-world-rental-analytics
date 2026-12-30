-- Source: Milestone 3 final report, SQL as documented (formatting only).
-- Historical university database context; do not run against a live/shared system.
BEGIN;
SET LOCAL ROLE team_074_2;
DO $$ BEGIN
  IF current_user <> 'team_074_2' THEN
    RAISE EXCEPTION 'Wrong role: %', current_user;
  END IF;
END $$;

CREATE VIEW team_074_2.v_unit_booking_status AS
SELECT b.booking_id, b.order_item_id, b.unit_id, b.start_date, b.end_date,
       CASE
         WHEN b.returned_at IS NOT NULL THEN 'returned'
         WHEN b.checkout_at IS NOT NULL THEN 'checked_out'


         ELSE 'reserved'
       END AS booking_status
FROM team_074_2.unit_booking AS b;

CREATE VIEW team_074_2.v_rental_unit_status AS
SELECT u.unit_id, u.product_id, u.serial_number,
       CASE
         WHEN EXISTS (SELECT 1 FROM team_074_2.unit_unavailability AS x
                       WHERE x.unit_id = u.unit_id
                         AND x.reason = 'retired')
            THEN 'retired'
         WHEN EXISTS (SELECT 1 FROM team_074_2.unit_unavailability AS x
                       WHERE x.unit_id = u.unit_id
                         AND x.start_date <= CURRENT_DATE
                         AND (x.end_date IS NULL OR x.end_date > CURRENT_DATE))
            THEN 'unavailable'
         ELSE 'available'
       END AS unit_status
FROM team_074_2.rental_unit AS u;

SELECT current_user AS active_role, viewname, viewowner
FROM pg_views
WHERE schemaname = 'team_074_2'
ORDER BY viewname;
COMMIT;
