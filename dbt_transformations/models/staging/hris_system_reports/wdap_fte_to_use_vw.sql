{{ config(alias='WDAP_FTE_TO_USE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{ source('HRIS_SYSTEM_REPORTS', 'WDAP_FTE_TO_USE') }}
)

SELECT * FROM stage_data
