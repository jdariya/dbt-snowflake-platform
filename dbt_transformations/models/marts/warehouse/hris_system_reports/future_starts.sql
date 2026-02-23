{{ config(alias='FUTURE_STARTS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ ref('future_starts_vw') }}
)

SELECT * FROM stage_data
