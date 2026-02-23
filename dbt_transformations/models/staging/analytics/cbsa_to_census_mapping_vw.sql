{{ config(alias='cbsa_to_census_mapping') }}

WITH stage_data AS (
    SELECT 
        *
    FROM
    {{source('ANALYTICS', "CBSA_TO_CENSUS_TRACT_MAPPING")}}
)

SELECT 
    *
FROM 
    stage_data