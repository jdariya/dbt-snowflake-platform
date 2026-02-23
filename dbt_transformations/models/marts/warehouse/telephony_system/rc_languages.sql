{{ config(alias='RC_LANGUAGES') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_languages_vw') }}
)

SELECT 
    *
FROM
    stage_data
