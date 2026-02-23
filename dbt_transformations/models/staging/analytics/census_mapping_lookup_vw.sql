{{ config(alias='census_mapping_lookup') }}

WITH stage_data AS (
    SELECT 
        *
    FROM
    {{source('ANALYTICS', "CENSUS_MAPPING_LOOKUP")}}
)

SELECT 
    *
FROM 
    stage_data