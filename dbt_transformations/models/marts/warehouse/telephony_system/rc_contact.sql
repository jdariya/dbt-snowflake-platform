{{ config(alias='RC_CONTACT') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_contact_vw') }}
)

SELECT 
    *
FROM
    stage_data
