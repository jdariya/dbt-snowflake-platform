{{ config(alias='ZT_GET_SESSION_DATA_PURE') }}
WITH stage_data AS (
    SELECT
        *
    FROM
       {{ ref('zt_get_session_data_pure_vw') }}
)

SELECT 
    *
FROM
    stage_data