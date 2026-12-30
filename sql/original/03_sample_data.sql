-- Source: Milestone 3 final report, SQL as documented (formatting only).
-- Historical university database context; do not run against a live/shared system.
BEGIN;
SET LOCAL ROLE team_074_2;
DO $$ BEGIN
  IF current_user <> 'team_074_2' THEN
    RAISE EXCEPTION 'Wrong role: %', current_user;
  END IF;
END $$;

INSERT INTO team_074_2.rental_unit (product_id, serial_number, acquired_date)
VALUES (1, 'TEST-P1-01', DATE '2025-03-15'),


       (1, 'TEST-P1-02', DATE '2025-03-15'),
       (1, 'TEST-P1-03', DATE '2024-06-01'),
       (1, 'TEST-P1-04', NULL),
       (2, 'TEST-P2-01', DATE '2025-05-20'),
       (2, 'TEST-P2-02', DATE '2025-05-20');

INSERT INTO team_074_2.unit_booking
  (order_item_id, unit_id, start_date, end_date,
   checkout_at, returned_at, checkout_condition, return_condition)
SELECT v.order_item_id, u.unit_id, v.start_date, v.start_date + oi.rental_days,
       v.checkout_at, v.returned_at, v.checkout_condition, v.return_condition
FROM (VALUES
  (1, 964808, 'TEST-P1-01', DATE '2026-08-17',
      TIMESTAMPTZ '2026-08-17 09:00-06', TIMESTAMPTZ '2026-08-19 09:00-06', 'good', 'good'),
  (2, 964830, 'TEST-P1-03', DATE '2026-08-17',
      TIMESTAMPTZ '2026-08-17 09:00-06', TIMESTAMPTZ '2026-08-21 09:00-06', 'good', 'damaged'),
  (3, 963032, 'TEST-P1-02', DATE '2027-01-10', NULL, NULL, NULL, NULL),
  (4, 966358, 'TEST-P1-02', DATE '2027-01-12', NULL, NULL, NULL, NULL),
  (5, 955963, 'TEST-P1-04', DATE '2027-01-09', NULL, NULL, NULL, NULL),
  (6, 964372, 'TEST-P2-01', DATE '2026-08-10',
      TIMESTAMPTZ '2026-08-10 09:00-06', TIMESTAMPTZ '2026-08-15 09:00-06', 'good', 'needs_cleaning'),
  (7, 963461, 'TEST-P2-01', DATE '2027-01-11', NULL, NULL, NULL, NULL),
  (8, 963461, 'TEST-P2-02', DATE '2027-01-11', NULL, NULL, NULL, NULL)
) AS v (row_no, order_item_id, serial_number, start_date,
        checkout_at, returned_at, checkout_condition, return_condition)
JOIN team_074_2.rental_unit AS u ON u.serial_number = v.serial_number
JOIN public.order_items AS oi ON oi.order_item_id = v.order_item_id
ORDER BY v.row_no;

INSERT INTO team_074_2.unit_unavailability (unit_id, reason, start_date, end_date, notes)
SELECT u.unit_id, v.reason, v.start_date, v.end_date, v.notes
FROM (VALUES
  (1, 'TEST-P1-03', 'repair', DATE '2026-08-21', NULL::date,
      'SYNTHETIC TEST DATA: damaged on return, awaiting repair'),
  (2, 'TEST-P2-01', 'cleaning', DATE '2026-08-15', DATE '2026-08-17',
      'SYNTHETIC TEST DATA: cleaning after return')
) AS v (row_no, serial_number, reason, start_date, end_date, notes)
JOIN team_074_2.rental_unit AS u ON u.serial_number = v.serial_number
ORDER BY v.row_no;

DO $$ BEGIN
  IF (SELECT count(*) FROM team_074_2.rental_unit) <> 6
     OR (SELECT count(*) FROM team_074_2.unit_booking) <> 8
     OR (SELECT count(*) FROM team_074_2.unit_unavailability) <> 2 THEN
    RAISE EXCEPTION 'Unexpected row counts; nothing saved';
  END IF;
END $$;

SELECT current_user AS active_role,
        (SELECT count(*) FROM team_074_2.rental_unit)         AS units,
        (SELECT count(*) FROM team_074_2.unit_booking)        AS bookings,
        (SELECT count(*) FROM team_074_2.unit_unavailability) AS unavailability;
COMMIT;
