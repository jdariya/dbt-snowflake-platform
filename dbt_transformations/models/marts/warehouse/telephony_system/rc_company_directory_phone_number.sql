{{ config(alias='RC_COMPANY_DIRECTORY_PHONE_NUMBER') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('rc_company_directory_phone_number_vw') }}
)

SELECT 
    *
FROM
    stage_data
