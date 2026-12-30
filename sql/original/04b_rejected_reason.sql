-- Source: Milestone 3 final report, SQL as documented (formatting only).
-- Historical university database context; do not run against a live/shared system.
BEGIN;
SET LOCAL ROLE team_074_2;
DO $$ BEGIN
  IF current_user <> 'team_074_2' THEN
    RAISE EXCEPTION 'Wrong role: %', current_user;
  END IF;
END $$;

INSERT INTO team_074_2.unit_unavailability (unit_id, reason, start_date, end_date, notes)
VALUES (6, 'lost', DATE '2027-02-01', DATE '2027-02-03',
        'DEMO 2: this row should be rejected');

ROLLBACK;
