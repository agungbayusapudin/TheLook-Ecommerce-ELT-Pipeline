WITH source AS (
    SELECT * FROM {{ source('thelook_raw', 'distribution_centers') }}
),

final AS (
    SELECT
        id              AS distribution_center_id,
        name            AS distribution_center_name,
        latitude,
        longitude
    FROM source
)

SELECT * FROM final
