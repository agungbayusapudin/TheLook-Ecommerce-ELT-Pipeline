WITH source AS (
    SELECT * FROM {{ source('thelook_raw', 'orders') }}
),

final AS (
    SELECT
        order_id,
        user_id,
        status,
        gender,
        created_at,
        returned_at,
        shipped_at,
        delivered_at,
        num_of_item
    FROM source
)

SELECT * FROM final
