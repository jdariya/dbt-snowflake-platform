{{ config(alias='RC_USER_CONFERENCE_SETTING') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_conference_setting_vw') }}
)

SELECT 
    *
FROM
    stage_data
