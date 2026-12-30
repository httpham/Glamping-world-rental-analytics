-- Portfolio adaptation: isolated schema names, synthetic order IDs, no campus role.
-- Run only in a fresh disposable PostgreSQL database.
BEGIN;
INSERT INTO portfolio_mvp.unit_unavailability (unit_id, reason, start_date, end_date, notes)
VALUES (6, 'lost', DATE '2027-02-01', DATE '2027-02-03',
        'DEMO 2: this row should be rejected');

ROLLBACK;
