
{{ config(
    alias='PEC_PROVIDERS_PR_VW'
)}}

WITH provider_stage_data AS (
    SELECT 
        *
    FROM
        {{ref('provider_vw')}} 
)

SELECT * FROM provider_stage_data
