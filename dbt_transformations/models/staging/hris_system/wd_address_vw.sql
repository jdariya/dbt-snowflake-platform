{{ config(alias='WD_ADDRESS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'ADDRESS')}}
)

SELECT * FROM stage_data
