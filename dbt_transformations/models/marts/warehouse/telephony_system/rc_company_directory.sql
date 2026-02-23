{{ config(alias='RC_COMPANY_DIRECTORY') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_company_directory_vw') }}
)

SELECT 
    *
FROM
    stage_data
