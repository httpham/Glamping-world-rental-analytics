-- Source: Milestone 3 final report, SQL as documented (formatting only).
-- Historical university database context; do not run against a live/shared system.
BEGIN;
SET LOCAL ROLE team_074_2;
DO $$ BEGIN
  IF current_user <> 'team_074_2' THEN
    RAISE EXCEPTION 'Wrong role: %', current_user;
  END IF;
END $$;

CREATE TABLE team_074_2.rental_unit (
   unit_id       bigint GENERATED ALWAYS AS IDENTITY
                 CONSTRAINT rental_unit_pkey PRIMARY KEY,
   product_id    bigint NOT NULL
                 CONSTRAINT rental_unit_product_fk
                 REFERENCES public.products (product_id),
   serial_number text NOT NULL
                 CONSTRAINT rental_unit_serial_uq UNIQUE,
   acquired_date date
                 CONSTRAINT rental_unit_acquired_ck
                 CHECK (acquired_date <= CURRENT_DATE),
   last_updated timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE team_074_2.unit_booking (
  booking_id         bigint GENERATED ALWAYS AS IDENTITY
                     CONSTRAINT unit_booking_pkey PRIMARY KEY,
  order_item_id      bigint NOT NULL
                     CONSTRAINT unit_booking_order_item_fk
                     REFERENCES public.order_items (order_item_id),
  unit_id            bigint NOT NULL


                     CONSTRAINT unit_booking_unit_fk
                     REFERENCES team_074_2.rental_unit (unit_id),
  start_date         date NOT NULL,
  end_date           date NOT NULL,
  checkout_at        timestamptz,
  returned_at        timestamptz,
  checkout_condition text
                     CONSTRAINT unit_booking_checkout_condition_ck
                     CHECK (checkout_condition IN ('good', 'needs_cleaning', 'damaged')),
  return_condition   text
                     CONSTRAINT unit_booking_return_condition_ck
                     CHECK (return_condition IN ('good', 'needs_cleaning', 'damaged')),
  CONSTRAINT unit_booking_item_unit_uq UNIQUE (order_item_id, unit_id),
  CONSTRAINT unit_booking_dates_ck CHECK (end_date > start_date),
  CONSTRAINT unit_booking_return_order_ck
    CHECK (returned_at IS NULL
           OR (checkout_at IS NOT NULL AND returned_at >= checkout_at)),
  CONSTRAINT unit_booking_checkout_pair_ck
    CHECK ((checkout_at IS NULL) = (checkout_condition IS NULL)),
  CONSTRAINT unit_booking_return_pair_ck
    CHECK ((returned_at IS NULL) = (return_condition IS NULL))
);

CREATE TABLE team_074_2.unit_unavailability (
   unavailability_id bigint GENERATED ALWAYS AS IDENTITY
                     CONSTRAINT unit_unavailability_pkey PRIMARY KEY,
   unit_id           bigint NOT NULL
                     CONSTRAINT unit_unavailability_unit_fk
                     REFERENCES team_074_2.rental_unit (unit_id),
   reason            text NOT NULL
                     CONSTRAINT unit_unavailability_reason_ck
                     CHECK (reason IN ('cleaning', 'repair', 'retired')),
   start_date        date NOT NULL,
   end_date          date,
   notes             text,
   CONSTRAINT unit_unavailability_dates_ck
     CHECK (end_date IS NULL OR end_date > start_date),
   CONSTRAINT unit_unavailability_retired_ck
     CHECK (reason <> 'retired' OR end_date IS NULL)
);

SELECT current_user AS active_role, tablename, tableowner
FROM pg_tables
WHERE schemaname = 'team_074_2'
ORDER BY tablename;
COMMIT;
