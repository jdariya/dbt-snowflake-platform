{{ config(alias='RC_ACCOUNT_BUSINESS_ADDRESS') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_account_business_address_vw') }}
)

SELECT 
    *
FROM
    stage_data
