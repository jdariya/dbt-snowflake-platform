{{config(materialized='table')}}
SELECT 
    ID,
    GUID,
    CASE_SPECIALITY_CODE,
    COUNTY_CODE,
    ODG_BENCHMARK,
    IS_DATE_OF_INJURY_REQUIRED,
    COUNTY,
    COMMENT_BOX_19
FROM {{ref('rtp_ft_case_i00255_condensed')}}
WHERE op IN ('i', 'u')