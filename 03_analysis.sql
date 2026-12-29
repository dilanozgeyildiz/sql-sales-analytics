-- name: monthly_growth
WITH m AS (SELECT strftime('%Y-%m', order_date) AS month, SUM(revenue) AS revenue FROM sales GROUP BY 1)
SELECT month, ROUND(revenue) AS revenue,
       ROUND(100.0 * (revenue / LAG(revenue) OVER w - 1), 1) AS growth_pct,
       ROUND(AVG(revenue) OVER (w ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)) AS rolling_3m,
       ROUND(SUM(revenue) OVER w) AS running_total
FROM m WINDOW w AS (ORDER BY month);

-- name: top3_products_per_category
WITH p AS (SELECT category, product_id, SUM(margin) AS margin FROM sales GROUP BY 1, 2),
r AS (SELECT *, DENSE_RANK() OVER (PARTITION BY category ORDER BY margin DESC) AS rnk FROM p)
SELECT category, rnk, product_id, ROUND(margin) AS margin FROM r WHERE rnk <= 3 ORDER BY category, rnk;

-- name: abc_analysis
WITH p AS (SELECT product_id, SUM(revenue) AS revenue FROM sales GROUP BY 1),
s AS (SELECT *, SUM(revenue) OVER (ORDER BY revenue DESC, product_id) - revenue AS before,
             SUM(revenue) OVER () AS total FROM p),
c AS (SELECT CASE WHEN before < 0.8 * total THEN 'A'
                  WHEN before < 0.95 * total THEN 'B' ELSE 'C' END AS class, revenue, total FROM s)
SELECT class, COUNT(*) AS products, ROUND(100 * SUM(revenue) / MAX(total), 1) AS revenue_pct
FROM c GROUP BY class;

-- name: inactive_customers
WITH o AS (
  SELECT customer_id, order_date,
         julianday(order_date) - julianday(LAG(order_date) OVER
           (PARTITION BY customer_id ORDER BY order_date)) AS gap
  FROM orders),
c AS (SELECT customer_id, COUNT(*) AS orders, AVG(gap) AS avg_gap, MAX(order_date) AS last_order
      FROM o GROUP BY customer_id)
SELECT customer_id, orders, ROUND(avg_gap) AS avg_gap_days,
       ROUND(julianday('2026-01-01') - julianday(last_order)) AS days_silent
FROM c WHERE orders >= 3 AND julianday('2026-01-01') - julianday(last_order) > 2 * avg_gap
ORDER BY days_silent DESC;

-- name: delivery_by_country
SELECT c.country, COUNT(*) AS delivered,
       ROUND(100.0 * AVG(o.delivery_date <= o.promised_date), 1) AS on_time_pct
FROM orders o JOIN customers c USING (customer_id)
WHERE o.delivery_date IS NOT NULL AND o.delivery_date >= o.order_date
GROUP BY c.country ORDER BY on_time_pct;

-- name: daily_moving_average
WITH RECURSIVE days(day) AS (
  SELECT '2025-01-01' UNION ALL SELECT date(day, '+1 day') FROM days WHERE day < '2025-12-31'),
d AS (SELECT order_date, SUM(revenue) AS revenue FROM sales GROUP BY 1)
SELECT day, ROUND(COALESCE(revenue, 0)) AS revenue,
       ROUND(AVG(COALESCE(revenue, 0)) OVER (ORDER BY day ROWS 6 PRECEDING)) AS avg_7d
FROM days LEFT JOIN d ON d.order_date = days.day;
