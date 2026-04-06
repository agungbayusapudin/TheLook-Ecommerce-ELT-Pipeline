WITH source AS (
    SELECT * FROM {{ source('thelook_raw', 'products') }}
),

final AS (
    SELECT
        id              AS product_id,
        cost,
        category,
        name            AS product_name,
        brand,
        retail_price,
        department,
        sku,
        distribution_center_id
    FROM source
)

SELECT * FROM final
