{{ config(alias='RC_CONTACT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'CONTACT')}}
)

SELECT * FROM stage_data
