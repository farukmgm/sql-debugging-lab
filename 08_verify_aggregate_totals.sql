SELECT
    SUM(total_units) AS units,
    SUM(total_spending) AS spending
FROM (
    SELECT
        o.item_id,
        SUM(o.quantity) AS total_units,
        SUM(o.quantity * o.price) AS total_spending
    FROM orders AS o
    GROUP BY o.item_id
);