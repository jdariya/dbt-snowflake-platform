{{ config(alias='RC_USER_CALL_HANDLING_RULE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_user_call_handling_rule_vw') }}
)

SELECT 
    *
FROM
    stage_data
