-- NEW portfolio fixture, not original company data.
-- Run in a NEW disposable PostgreSQL database. No access to a school system is needed.
-- CREATE SCHEMA intentionally fails if the names already exist.
BEGIN;
CREATE SCHEMA portfolio_source;
CREATE SCHEMA portfolio_mvp;
CREATE TABLE portfolio_source.products (
  product_id bigint PRIMARY KEY,
  name text NOT NULL,
  for_rent boolean NOT NULL
);
CREATE TABLE portfolio_source.order_items (
  order_item_id bigint PRIMARY KEY,
  product_id bigint NOT NULL REFERENCES portfolio_source.products,
  quantity integer NOT NULL CHECK (quantity > 0),
  is_rental boolean NOT NULL,
  rental_days integer NOT NULL CHECK (rental_days > 0)
);
INSERT INTO portfolio_source.products VALUES
  (1, 'Demo two-person tent', true),
  (2, 'Demo three-person tent', true);
-- Durations chosen to reproduce the reservation periods documented in Milestone 3.
INSERT INTO portfolio_source.order_items VALUES
  (101,1,2,true,2),
  (102,1,2,true,4),
  (103,1,2,true,5),
  (104,1,2,true,3),
  (105,1,1,true,2),
  (106,2,2,true,5),
  (107,2,2,true,7),
  (108,2,1,true,3);
COMMIT;
