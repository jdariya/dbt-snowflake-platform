{{ config(alias='HRBP_TERMINATIONS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ source('HRIS_SYSTEM_REPORTS', 'HRBP_TERMINATIONS') }}
)

SELECT * FROM stage_data
