
{{ config(
    alias='PEC_PROVIDERS_VW'
)}}

WITH provider_stage_data AS (
    SELECT 
        *
    FROM
        {{ ref('provider') }}
)

SELECT * FROM provider_stage_data
