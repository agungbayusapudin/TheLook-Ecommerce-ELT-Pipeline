WITH source AS (
    SELECT * FROM {{ ref('stg_inventory_items') }}
),
distribution_center AS (
    SELECT * FROM {{ ref('stg_distribution_center') }}
)

SELECT
    i.inventory_item_id,
    i.product_id,
    i.product_name,
    i.product_brand,
    i.product_category,
    i.product_department,
    i.product_sku,
    i.cost,
    i.product_retail_price,
    i.created_at,
    i.sold_at,
    dc.distribution_center_name
FROM source i
LEFT JOIN distribution_center dc ON i.product_distribution_center_id = dc.distribution_center_id
