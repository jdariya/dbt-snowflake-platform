{{ config(alias='RC_USER_FEATURE_PARAM') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_FEATURE_PARAM')}}
)

SELECT * FROM stage_data
