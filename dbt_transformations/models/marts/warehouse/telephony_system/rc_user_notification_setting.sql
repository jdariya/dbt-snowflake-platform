{{ config(alias='RC_USER_NOTIFICATION_SETTING') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_notification_setting_vw') }}
)

SELECT 
    *
FROM
    stage_data
