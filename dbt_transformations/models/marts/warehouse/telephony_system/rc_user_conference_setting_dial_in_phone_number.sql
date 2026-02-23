{{ config(alias='RC_USER_CONFERENCE_SETTING_DIAL_IN_PHONE_NUMBER') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_conference_setting_dial_in_phone_number_vw') }}
)

SELECT 
    *
FROM
    stage_data
