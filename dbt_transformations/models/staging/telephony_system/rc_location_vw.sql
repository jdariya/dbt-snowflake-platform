{{ config(alias='RC_LOCATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'LOCATION')}}
)

SELECT * FROM stage_data
