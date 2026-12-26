SELECT
    c.customer_name,
    SUM(o.quantity * o.price) AS total_spending
FROM customers AS c
JOIN orders AS o
    ON o.customer_id = c.id
GROUP BY
    c.id,
    c.customer_name
ORDER BY total_spending DESC;