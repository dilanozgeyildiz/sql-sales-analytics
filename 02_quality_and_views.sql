-- name: data_quality
SELECT 'non_positive_quantity' AS issue, COUNT(*) AS rows FROM order_items WHERE quantity <= 0
UNION ALL SELECT 'missing_delivery_date', COUNT(*) FROM orders WHERE delivery_date IS NULL
UNION ALL SELECT 'delivered_before_ordered', COUNT(*) FROM orders WHERE delivery_date < order_date;

-- name: create_view
CREATE VIEW sales AS
SELECT o.order_id, o.customer_id, c.country, o.order_date, p.product_id, p.category,
       i.quantity, i.quantity * p.price AS revenue, i.quantity * (p.price - p.cost) AS margin
FROM order_items i
JOIN orders o USING (order_id)
JOIN customers c USING (customer_id)
JOIN products p USING (product_id)
WHERE i.quantity > 0;
