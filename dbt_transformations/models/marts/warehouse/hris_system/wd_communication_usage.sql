{{ config(alias='WD_COMMUNICATION_USAGE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('wd_communication_usage_vw') }}
)

SELECT 
    *
FROM
    stage_data
