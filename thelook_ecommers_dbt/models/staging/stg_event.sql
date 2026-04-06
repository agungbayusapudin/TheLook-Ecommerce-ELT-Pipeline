WITH source AS (
    SELECT * FROM {{ source('thelook_raw', 'events') }}
),

final AS (
    SELECT
        id              AS event_id,
        user_id,
        sequence_number,
        session_id,
        created_at,
        ip_address,
        city,
        state,
        postal_code,
        browser,
        traffic_source,
        uri,
        event_type
    FROM source
)

SELECT * FROM final
