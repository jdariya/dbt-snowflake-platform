{{ config(alias='EHR_SYSTEM_PLANNING_SYSTEM_MAP') }}

WITH stage_data AS ( 
    SELECT
    CODE,
    concat(DESCRIPTION_1, '-', DESCRIPTION_2) as Cost_Center_Code,
    DESCRIPTION_2 AS Adaptive_Level_Code
    FROM {{ref('rtp_dm_custom_table_value')}}
    WHERE CUSTOM_TABLE_CODE = 'GLLOC'
)

SELECT 
    *
FROM 
    stage_data