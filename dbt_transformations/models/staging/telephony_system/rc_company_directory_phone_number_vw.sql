{{ config(alias='RC_COMPANY_DIRECTORY_PHONE_NUMBER') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'COMPANY_DIRECTORY_PHONE_NUMBER')}}
)

SELECT * FROM stage_data
