{{ config(alias='RC_MEETING_SETTING') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_meeting_setting_vw') }}
)

SELECT 
    *
FROM
    stage_data
