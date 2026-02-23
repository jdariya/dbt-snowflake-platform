{{ config(alias='RC_IVR_PROMPT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_ivr_prompt_vw') }}
)

SELECT 
    *
FROM
    stage_data
