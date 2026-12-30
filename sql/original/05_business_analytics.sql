-- Source: Group2_Final_Concise.docx, Section 3 (Queries 1-10).
-- Original reported SELECT queries; no source data or credentials included.
-- Historical analytical queries require the course dataset. Not designed for the demo fixture.
-- Run one query at a time. Q3 uses rental lines, not order counts.

-- Q1: Rental revenue by year
SELECT EXTRACT(YEAR FROM o.order_date)::int AS year,
   COUNT(*) AS rental_lines,
   SUM(oi.quantity * oi.rental_days) AS unit_days,
   ROUND(SUM(oi.unit_price * oi.quantity * oi.rental_days), 2) AS realized_revenue,
   ROUND(SUM(oi.unit_price * oi.quantity * oi.rental_days)
      / SUM(oi.quantity * oi.rental_days), 2) AS revenue_per_unit_day
FROM public.order_items oi
JOIN public.orders o ON o.order_id = oi.order_id
WHERE oi.is_rental AND o.status IN ('completed', 'paid')
GROUP BY year
ORDER BY year;

-- Q2: Rental revenue by category
SELECT p.category,
   SUM(oi.quantity * oi.rental_days) AS unit_days,
   ROUND(SUM(oi.unit_price * oi.quantity * oi.rental_days), 2) AS realized_revenue,
   ROUND(SUM(oi.unit_price * oi.quantity * oi.rental_days)
      / SUM(oi.quantity * oi.rental_days), 2) AS revenue_per_unit_day
FROM public.order_items oi
JOIN public.orders o ON o.order_id = oi.order_id
JOIN public.products p ON p.product_id = oi.product_id
WHERE oi.is_rental AND o.status IN ('completed', 'paid')
GROUP BY p.category
ORDER BY realized_revenue DESC;

-- Q3: Historical demand and cancellations
SELECT EXTRACT(YEAR FROM o.order_date)::int AS year,
   SUM(oi.quantity * oi.rental_days) FILTER (WHERE o.status <> 'cancelled') AS unit_days_demand,
   COUNT(*) AS rental_lines,
   COUNT(*) FILTER (WHERE o.status = 'cancelled') AS cancelled_lines,
   ROUND(100.0 * COUNT(*) FILTER (WHERE o.status = 'cancelled') / COUNT(*), 1) AS pct_cancelled
FROM public.order_items oi
JOIN public.orders o ON o.order_id = oi.order_id
WHERE oi.is_rental
GROUP BY year
ORDER BY year;

-- Q4: Seasonality
WITH u AS (
 SELECT EXTRACT(MONTH FROM o.order_date)::int AS mo,
     SUM(oi.quantity * oi.rental_days) AS unit_days
 FROM public.order_items oi
 JOIN public.orders o ON o.order_id = oi.order_id
 WHERE oi.is_rental AND o.status <> 'cancelled'
  AND o.order_date >= DATE '2022-01-01' AND o.order_date < DATE '2026-01-01'
 GROUP BY mo),
d AS (
 SELECT EXTRACT(MONTH FROM day)::int AS mo, COUNT(*) AS days
 FROM generate_series(DATE '2022-01-01', DATE '2025-12-31', INTERVAL '1 day') AS day
 GROUP BY mo)
SELECT u.mo AS month, u.unit_days, d.days,
    ROUND(u.unit_days::numeric / d.days) AS unit_days_per_day,
    ROUND(100 * (u.unit_days::numeric / d.days)
       / (SUM(u.unit_days) OVER () / SUM(d.days) OVER ()), 0) AS index_100_is_average
FROM u JOIN d ON d.mo = u.mo
ORDER BY u.mo;

-- Q5: Estimated fleet requirements and cost
WITH m AS (
  SELECT oi.product_id, EXTRACT(MONTH FROM o.order_date)::int AS mo,
      SUM(oi.quantity * oi.rental_days) AS unit_days
  FROM public.order_items oi
  JOIN public.orders o ON o.order_id = oi.order_id
  WHERE oi.is_rental AND o.status <> 'cancelled'
   AND o.order_date >= DATE '2025-01-01' AND o.order_date < DATE '2026-01-01'
  GROUP BY oi.product_id, mo),
f AS (
  SELECT product_id,
      ROUND(SUM(unit_days) / 365.0) AS units_avg_day,
      ROUND(MAX(unit_days / EXTRACT(DAY FROM (make_date(2025, mo, 1)
        + INTERVAL '1 month - 1 day')))) AS units_busy_month
  FROM m GROUP BY product_id),
c AS (
  SELECT product_id,
      COALESCE(AVG(unit_cost) FILTER (WHERE purchase_date >= DATE '2025-01-01'),
          AVG(unit_cost)) AS unit_cost
  FROM public.supplier_purchases GROUP BY product_id),
r AS (
  SELECT oi.product_id, SUM(oi.unit_price * oi.quantity * oi.rental_days) AS revenue_2025
  FROM public.order_items oi JOIN public.orders o ON o.order_id = oi.order_id
  WHERE oi.is_rental AND o.status IN ('completed', 'paid')
   AND o.order_date >= DATE '2025-01-01' AND o.order_date < DATE '2026-01-01'
  GROUP BY oi.product_id)
SELECT p.category, COUNT(*) AS products,
     SUM(f.units_avg_day) AS units_avg_day,
     SUM(f.units_busy_month) AS units_busy_month,
     ROUND(SUM(f.units_avg_day * c.unit_cost)) AS cost_avg_fleet,
     ROUND(SUM(f.units_busy_month * c.unit_cost)) AS cost_busy_fleet,

   ROUND(SUM(r.revenue_2025)) AS revenue_2025,
   ROUND(12 * SUM(f.units_busy_month * c.unit_cost) / SUM(r.revenue_2025), 1) AS payback_months
FROM f
JOIN public.products p ON p.product_id = f.product_id
JOIN c ON c.product_id = f.product_id
LEFT JOIN r ON r.product_id = f.product_id
GROUP BY ROLLUP (p.category)
ORDER BY (p.category IS NULL), cost_busy_fleet DESC;

-- Q6: Utilization proxy for four rental-only products
WITH m AS (
 SELECT oi.product_id, EXTRACT(MONTH FROM o.order_date)::int AS mo,
     SUM(oi.quantity * oi.rental_days) AS unit_days
 FROM public.order_items oi JOIN public.orders o ON o.order_id = oi.order_id
 WHERE oi.is_rental AND o.status <> 'cancelled' AND oi.product_id IN (61, 62, 63, 64)
  AND o.order_date >= DATE '2025-01-01' AND o.order_date < DATE '2026-01-01'
 GROUP BY oi.product_id, mo),
y AS (
 SELECT product_id, SUM(unit_days) AS unit_days_2025,
     ROUND(MAX(unit_days / EXTRACT(DAY FROM (make_date(2025, mo, 1)
        + INTERVAL '1 month - 1 day')))) AS units_out_busy_month
 FROM m GROUP BY product_id),
o AS (
 SELECT product_id, SUM(quantity) AS units_owned
 FROM public.supplier_purchases
 WHERE purchase_date <= DATE '2025-12-31' AND product_id IN (61, 62, 63, 64)
 GROUP BY product_id)
SELECT p.name, o.units_owned, y.unit_days_2025,
    ROUND(100.0 * y.unit_days_2025 / (o.units_owned * 365), 1) AS utilization_pct,
    y.units_out_busy_month
FROM y JOIN o USING (product_id) JOIN public.products p USING (product_id)
ORDER BY p.product_id;

-- Q7: List versus charged price
SELECT COALESCE(c.customer_type, 'ALL CUSTOMERS') AS customer_type,
   ROUND(SUM(p.rental_price_day * oi.quantity * oi.rental_days), 2) AS revenue_at_list_price,
   ROUND(SUM(oi.unit_price * oi.quantity * oi.rental_days), 2) AS revenue_actually_charged,
   ROUND(100 * (1 - SUM(oi.unit_price * oi.quantity * oi.rental_days)
            / SUM(p.rental_price_day * oi.quantity * oi.rental_days)), 1) AS discount_pct
FROM public.order_items oi
JOIN public.orders o ON o.order_id = oi.order_id
JOIN public.customers c ON c.customer_id = o.customer_id
JOIN public.products p ON p.product_id = oi.product_id
WHERE oi.is_rental AND o.status IN ('completed', 'paid')
GROUP BY ROLLUP (c.customer_type)
ORDER BY (c.customer_type IS NULL), c.customer_type;

-- Q8: Gross recovery days
WITH cost AS (
 SELECT product_id, ROUND(AVG(unit_cost), 2) AS avg_unit_cost
 FROM public.supplier_purchases
 WHERE purchase_date >= DATE '2025-01-01'
 GROUP BY product_id),
rev AS (
 SELECT oi.product_id, SUM(oi.unit_price * oi.quantity * oi.rental_days) AS revenue_2025
 FROM public.order_items oi JOIN public.orders o ON o.order_id = oi.order_id
 WHERE oi.is_rental AND o.status IN ('completed', 'paid')
  AND o.order_date >= DATE '2025-01-01' AND o.order_date < DATE '2026-01-01'
 GROUP BY oi.product_id)
SELECT p.product_id, p.name, p.rental_price_day AS price_per_day, c.avg_unit_cost,
    ROUND(c.avg_unit_cost / p.rental_price_day, 1) AS breakeven_rental_days,
    ROUND(r.revenue_2025) AS revenue_2025
FROM public.products p
JOIN cost c ON c.product_id = p.product_id
JOIN rev r ON r.product_id = p.product_id
WHERE p.for_rent
ORDER BY r.revenue_2025 DESC
LIMIT 10;

-- Q9: Supplier cost and price changes
WITH c AS (
 SELECT product_id,
    AVG(unit_cost) FILTER (WHERE EXTRACT(YEAR FROM purchase_date) = 2022) AS cost_2022,
    AVG(unit_cost) FILTER (WHERE EXTRACT(YEAR FROM purchase_date) = 2026) AS cost_2026
 FROM public.supplier_purchases
 GROUP BY product_id)
SELECT COUNT(*) AS rental_products_compared,
   ROUND(AVG(100 * (c.cost_2026 - c.cost_2022) / c.cost_2022), 1) AS avg_cost_change_pct,
   ROUND(MIN(100 * (c.cost_2026 - c.cost_2022) / c.cost_2022), 1) AS smallest_change_pct,
   ROUND(MAX(100 * (c.cost_2026 - c.cost_2022) / c.cost_2022), 1) AS largest_change_pct,
   COUNT(*) FILTER (WHERE c.cost_2026 > c.cost_2022) AS products_with_higher_cost,
   (SELECT COUNT(*) FROM public.price_history WHERE price_type = 'rental_day') AS rental_price_rows,
   (SELECT COUNT(DISTINCT product_id) FROM public.price_history
    WHERE price_type = 'rental_day') AS products_with_rental_price
FROM c
JOIN public.products p ON p.product_id = c.product_id
WHERE p.for_rent AND c.cost_2022 IS NOT NULL AND c.cost_2026 IS NOT NULL;

-- Q10: MVP unit booking totals
SELECT u.unit_id, u.serial_number, p.name AS product,
   COUNT(b.booking_id) AS bookings,
   COALESCE(SUM(b.end_date - b.start_date), 0) AS booked_days
FROM team_074_2.rental_unit u
JOIN public.products p ON p.product_id = u.product_id
LEFT JOIN team_074_2.unit_booking b ON b.unit_id = u.unit_id
GROUP BY u.unit_id, u.serial_number, p.name
ORDER BY u.unit_id;
