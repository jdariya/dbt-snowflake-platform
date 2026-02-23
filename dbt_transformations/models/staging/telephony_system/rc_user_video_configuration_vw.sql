{{ config(alias='RC_USER_VIDEO_CONFIGURATION') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'USER_VIDEO_CONFIGURATION')}}
)

SELECT * FROM stage_data
