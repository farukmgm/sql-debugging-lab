
-- SQL Troubleshooting Case Study #001
-- Deliberate JOIN error: preserve this original version.

SELECT
    c.customer_name,
    oi.item_name,
    SUM(o.quantity) AS total_units,
    SUM(o.quantity * o.price) AS total_spending
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.id
JOIN order_items AS oi
    ON oi.id = o.customer_id
GROUP BY
    c.id,
    c.customer_name,
    oi.id,
    oi.item_name
ORDER BY
    c.customer_name,
    oi.item_name;
