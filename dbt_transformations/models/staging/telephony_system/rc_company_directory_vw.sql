{{ config(alias='RC_COMPANY_DIRECTORY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'COMPANY_DIRECTORY')}}
)

SELECT * FROM stage_data
