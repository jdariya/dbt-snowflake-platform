{{ config(alias='WD_WORKER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'WORKER')}}
)

SELECT * FROM stage_data
