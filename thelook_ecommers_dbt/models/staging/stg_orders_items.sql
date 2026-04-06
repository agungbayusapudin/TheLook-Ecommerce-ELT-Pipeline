WITH source AS (
    SELECT * FROM {{ source('thelook_raw', 'order_items') }}
),

final AS (
    SELECT
        id              AS order_item_id,
        order_id,
        user_id,
        product_id,
        inventory_item_id,
        status,
        created_at,
        shipped_at,
        delivered_at,
        returned_at,
        sale_price
    FROM source
)

SELECT * FROM final
