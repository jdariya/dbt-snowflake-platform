{{ config(alias='RC_CALL_RECORDING_SETTING') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_call_recording_setting_vw') }}
)

SELECT 
    *
FROM
    stage_data
