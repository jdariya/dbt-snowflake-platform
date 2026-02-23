
{{ config(
    alias='PEC_SPECIALTIES_PR_VW'
)}}

WITH specialties_stage_data AS (
    SELECT
        *
    FROM
        {{ref('specialties_vw')}}
)

SELECT * FROM specialties_stage_data
