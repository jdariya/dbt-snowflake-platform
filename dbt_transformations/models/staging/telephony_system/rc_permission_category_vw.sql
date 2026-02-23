{{ config(alias='RC_PERMISSION_CATEGORY') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'PERMISSION_CATEGORY')}}
)

SELECT * FROM stage_data
