{{ config(alias='RC_INCLUDED_PERMISSION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'INCLUDED_PERMISSION')}}
)

SELECT * FROM stage_data
