{{ config(alias='PHYSICIAN_GROUPS_OVERVIEW') }}
 
WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('DEFINITIVE_HEALTHCARE', 'PHYSICIAN_GROUPS_OVERVIEW')}}
)
 
SELECT * FROM stage_data