{{ config(alias='CLINIC_MASTER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('CLINIC_MASTER', "MASTER_COST_LIST_COST_NUMBERS")}}
)

SELECT * FROM stage_data