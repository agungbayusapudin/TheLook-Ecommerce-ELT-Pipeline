WITH source AS (
    SELECT * FROM {{ source('thelook_raw', 'users') }}
),

final AS (
    SELECT
        id              AS user_id,
        first_name,
        last_name,
        email,
        age,
        gender,
        country,
        city,
        state,
        postal_code,
        latitude,
        longitude,
        traffic_source,
        created_at
    FROM source
)

SELECT * FROM final
