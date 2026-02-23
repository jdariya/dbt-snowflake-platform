{{ config(alias='FUTURE_STARTS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ source('HRIS_SYSTEM_REPORTS', 'FUTURE_STARTS') }}
)

SELECT * FROM stage_data
