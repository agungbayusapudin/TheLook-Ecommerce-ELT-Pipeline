WITH source AS (
    SELECT * FROM {{ ref('stg_product') }}
),
distribution_center AS (
    SELECT * FROM {{ ref('stg_distribution_center') }}
)

SELECT
    p.product_id,
    p.product_name,
    p.brand,
    p.category,
    p.department,
    p.sku,
    p.cost,
    p.retail_price,
    dc.distribution_center_name
FROM source p
LEFT JOIN distribution_center dc ON p.distribution_center_id = dc.distribution_center_id
