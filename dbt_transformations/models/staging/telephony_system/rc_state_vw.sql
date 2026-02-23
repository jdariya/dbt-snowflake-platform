{{ config(alias='RC_STATE') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'STATE')}}
)

SELECT * FROM stage_data
