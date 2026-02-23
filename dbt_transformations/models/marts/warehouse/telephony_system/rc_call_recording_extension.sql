{{ config(alias='RC_CALL_RECORDING_EXTENSION') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_call_recording_extension_vw') }}
)

SELECT 
    *
FROM
    stage_data
