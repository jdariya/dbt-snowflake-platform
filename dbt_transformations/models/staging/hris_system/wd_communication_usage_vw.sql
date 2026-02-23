{{ config(alias='WD_COMMUNICATION_USAGE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('HRIS_SYSTEM', 'COMMUNICATION_USAGE')}}
)

SELECT * FROM stage_data
