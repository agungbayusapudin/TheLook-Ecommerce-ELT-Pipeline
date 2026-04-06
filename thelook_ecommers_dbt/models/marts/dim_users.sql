WITH source AS (
    SELECT * FROM {{ ref('stg_user') }}
)

SELECT
    user_id,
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
