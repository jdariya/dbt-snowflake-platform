{{ config(alias='EHR_SYSTEM_TABLE_UPDATE_SCHEDULE') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('EHR_SYSTEM', "EHR_SYSTEM_TABLE_UPDATE_SCHEDULE")}}
)

SELECT * FROM stage_data