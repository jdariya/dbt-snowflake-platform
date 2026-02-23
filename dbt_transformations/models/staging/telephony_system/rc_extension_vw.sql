{{ config(alias='RC_EXTENSION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'EXTENSION')}}
)

SELECT * FROM stage_data
