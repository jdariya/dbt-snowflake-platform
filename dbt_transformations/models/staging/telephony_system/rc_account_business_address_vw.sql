{{ config(alias='RC_ACCOUNT_BUSINESS_ADDRESS') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'ACCOUNT_BUSINESS_ADDRESS')}}
)

SELECT * FROM stage_data
