SELECT
    customer_name,
    item_name,
    SUM(quantity),
    SUM(quantity * price) AS spendings
FROM customers
JOIN orders
    ON customer_id = customers.id
JOIN order_items
    ON order_items.id = item_id
GROUP BY
    customers.id;

