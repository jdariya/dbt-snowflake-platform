{{ config(alias='PHYSICIANS_OVERVIEW') }}
 
WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('DEFINITIVE_HEALTHCARE', 'PHYSICIANS_OVERVIEW')}}
)
 
SELECT * FROM stage_data