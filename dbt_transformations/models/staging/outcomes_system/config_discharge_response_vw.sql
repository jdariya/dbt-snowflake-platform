{{ config(alias='OUTCOMES_SYSTEM_CONFIG_DISCHARGE_RESPONSE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('OUTCOMES_SYSTEM', "CONFIGDISCHARGERESPONSE")}}
)

SELECT * FROM stage_data