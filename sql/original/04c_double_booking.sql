-- Source: Milestone 3 final report, SQL as documented (formatting only).
-- Historical university database context; do not run against a live/shared system.
BEGIN;
SET LOCAL ROLE team_074_2;
DO $$ BEGIN
  IF current_user <> 'team_074_2' THEN
    RAISE EXCEPTION 'Wrong role: %', current_user;
  END IF;
END $$;

INSERT INTO team_074_2.unit_booking (order_item_id, unit_id, start_date, end_date)
VALUES (963781, 6, DATE '2027-01-13', DATE '2027-01-16');

SELECT current_user AS active_role, booking_id, order_item_id, unit_id,
       start_date, end_date
FROM team_074_2.unit_booking
WHERE unit_id = 6
ORDER BY start_date;

ROLLBACK;
