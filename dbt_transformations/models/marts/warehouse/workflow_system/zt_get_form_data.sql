{{ config(alias='ZT_GET_FORM_DATA') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('zt_get_form_data_vw') }}
)

SELECT 
    *
FROM
    stage_data