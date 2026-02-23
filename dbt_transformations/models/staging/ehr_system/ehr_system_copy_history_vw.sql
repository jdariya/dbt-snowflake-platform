{{ config(alias='EHR_SYSTEM_COPY_HISTORY') }}

WITH stage_data AS (
    SELECT
    *
    FROM
    {{source('EHR_SYSTEM', "EHR_SYSTEM_COPY_HISTORY")}}
)

SELECT * FROM stage_data