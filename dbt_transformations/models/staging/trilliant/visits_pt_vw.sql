{{ config(alias='VISITS_PT') }}

WITH stage_data AS (
    SELECT
        *
    FROM {{ source('TRILLIANT', "VISITS_PT") }}
)

SELECT * FROM stage_data