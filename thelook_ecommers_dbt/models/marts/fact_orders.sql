WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),
order_items AS (
    SELECT * FROM {{ ref('stg_orders_items') }}
)

SELECT
    o.order_id,
    o.user_id,
    o.status,
    o.gender,
    o.created_at,
    o.shipped_at,
    o.delivered_at,
    o.returned_at,
    COUNT(oi.order_item_id)     AS total_items,
    SUM(oi.sale_price)          AS total_revenue,
    AVG(oi.sale_price)          AS avg_item_price
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8
