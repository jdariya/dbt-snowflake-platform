{{ config(alias='COST_CENTER_ALERT') }}

WITH stage_data AS (
    SELECT 
        *
    FROM
        {{source('CLINIC_MASTER', "MASTER_COST_LIST_COST_NUMBERS")}} 
)

SELECT * FROM stage_data

