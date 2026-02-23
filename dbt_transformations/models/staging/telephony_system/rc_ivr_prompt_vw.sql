{{ config(alias='RC_IVR_PROMPT') }}

WITH stage_data AS (
    SELECT
        *
    FROM
    {{source('TELEPHONY_SYSTEM', 'IVR_PROMPT')}}
)

SELECT * FROM stage_data
