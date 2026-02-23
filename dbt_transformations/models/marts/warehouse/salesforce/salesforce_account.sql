{{ config(alias='SALESFORCE_ACCOUNT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('salesforce_account_vw') }}
)

SELECT 
    *
FROM
    stage_data
