{{ config(alias='RC_USER_VIDEO_CONFIGURATION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_video_configuration_vw') }}
)

SELECT 
    *
FROM
    stage_data
